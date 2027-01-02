#include <ApplicationServices/ApplicationServices.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <stdatomic.h>
#include <stdint.h>
#include <time.h>

/*
 * Sunshine macOS Input & Cursor Fix:
 * 1. Dynamically queries active main display bounds (cached for 250ms to avoid
 *    a synchronous WindowServer Mach IPC round-trip on every mouse packet).
 * 2. Interposes CGEventPost: on the first synthetic mouse move after any click
 *    or keystroke, explicitly calls CGDisplayShowCursor() (with SetsCursorInBackground)
 *    so macOS unhides the cursor without relying on deprecated CGCursorIsVisible()
 *    and without touching the cursor while typing.
 */

typedef int CGSConnectionID;
typedef CGSConnectionID (*CGSMainConnectionID_fn)(void);
typedef CGError (*CGSSetConnectionProperty_fn)(CGSConnectionID cid, CGSConnectionID targetCID, CFStringRef key, CFTypeRef value);

static void enable_background_cursor(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CGSMainConnectionID_fn get_conn = (CGSMainConnectionID_fn)dlsym(RTLD_DEFAULT, "CGSMainConnectionID");
        if (!get_conn) {
            get_conn = (CGSMainConnectionID_fn)dlsym(RTLD_DEFAULT, "_CGSDefaultConnection");
        }
        CGSSetConnectionProperty_fn set_prop = (CGSSetConnectionProperty_fn)dlsym(RTLD_DEFAULT, "CGSSetConnectionProperty");
        if (get_conn && set_prop) {
            CGSConnectionID cid = get_conn();
            set_prop(cid, cid, CFSTR("SetsCursorInBackground"), kCFBooleanTrue);
        }
    });
}

CGRect my_CGDisplayBounds(CGDirectDisplayID display) {
    (void)display;
    static CGRect cached_bounds = {{0.0, 0.0}, {0.0, 0.0}};
    static uint64_t last_ns = 0;

    uint64_t now_ns = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    if (cached_bounds.size.width > 0.0 && (now_ns - last_ns) < 250000000ULL) {
        return cached_bounds;
    }

    CGDirectDisplayID main_id = CGMainDisplayID();
    CGDisplayModeRef mode = CGDisplayCopyDisplayMode(main_id);
    CGFloat w = 0, h = 0;
    if (mode) {
        w = (CGFloat)CGDisplayModeGetWidth(mode);
        h = (CGFloat)CGDisplayModeGetHeight(mode);
        CFRelease(mode);
    } else {
        w = (CGFloat)CGDisplayPixelsWide(main_id);
        h = (CGFloat)CGDisplayPixelsHigh(main_id);
    }
    cached_bounds = CGRectMake(0.0, 0.0, w, h);
    last_ns = now_ns;
    return cached_bounds;
}

void my_CGEventPost(CGEventTapLocation tap, CGEventRef event) {
    static _Atomic int need_unhide = 0;
    CGEventType type = event ? CGEventGetType(event) : kCGEventNull;

    if (type == kCGEventKeyDown ||
        type == kCGEventLeftMouseDown ||
        type == kCGEventLeftMouseUp) {
        atomic_store(&need_unhide, 1);
    } else if (type == kCGEventMouseMoved ||
               type == kCGEventLeftMouseDragged ||
               type == kCGEventRightMouseDragged ||
               type == kCGEventOtherMouseDragged) {
        if (atomic_exchange(&need_unhide, 0) == 1) {
            enable_background_cursor();
            CGDisplayShowCursor(CGMainDisplayID());
        }
    }

    CGEventPost(tap, event);
}

struct interpose_s {
    const void *replacement;
    const void *original;
};

__attribute__((used, section("__DATA,__interpose")))
static const struct interpose_s interposers[] = {
    { (const void *)my_CGDisplayBounds, (const void *)CGDisplayBounds },
    { (const void *)my_CGEventPost, (const void *)CGEventPost },
};
