
// media-picker-proxy — media.hemati.com reverse proxy for the AIOStreams family picker.
// Hides the /jellyfin/<uuid>/<blob> credential prefix: it lives in this Worker's secret
// env (PICKER_PREFIX), never in DNS, the client-facing URL chain, or this repo.
// Streaming passes through; WebSocket upgrades are forwarded by returning the upstream
// response. Rollback: remove the media.hemati.com/* Worker route (tunnel ingress fallback).
const UPSTREAM = "https://aiostreams.hemati.com";

// Origin-root assets that must NOT get the picker prefix (served at upstream root).
const ROOT_PATH_RE = /^\/(jellyfin-web\/|stremio\/|cdn-cgi\/|logo\.png|favicon\.ico|icon0\.svg|web-app-manifest-192x192\.png)/;

// Reduce "/jellyfin/<uuid>/<blob>/rest" (blob full or masked) -> "/rest" for the client.
function stripPickerMount(v) {
  const idx = v.indexOf("/jellyfin/");
  if (idx === -1) return v;
  const path = v.slice(idx);
  const m = path.match(/^\/jellyfin\/[^/]+\/[^/]+(\/.*)?$/);
  if (!m) return v;
  return v.slice(0, idx) + (m[1] || "/");
}

// Responses with these content types get their body scanned for the picker prefix
// (AIOStreams embeds "/jellyfin/<uuid>/<blob>/web/manifest.json" in the mounted /web/
// page's HTML) — occurrences are stripped so no blob reaches the client's page source.
const REWRITE_TYPES = /^(text\/html|text\/plain|application\/(json|javascript))\b/i;

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const incoming = url.pathname + url.search;

// The picker-mount web app at /web/ calls the API with ABSOLUTE /jellyfin/<api> paths
// (e.g. /jellyfin/System/Info/Public). On the direct mount upstream sees these under
// /jellyfin/<uuid>/<blob>/... (pinSignIn:true → profile picker); unrewritten they hit
// the upstream root (pinSignIn:false → configurator sign-in). So: /jellyfin/ paths
// whose second segment is the config UUID are already mount-shaped and pass through;
// any other /jellyfin/ path is an app API call and gets the mount prepended.
const MOUNT_UUID = env.PICKER_PREFIX.split("/")[2];

    let target;
    if (url.pathname === "/" || url.pathname === "") {
      // root GETs the mounted page (which 302s to /web/ upstream)
      target = UPSTREAM + env.PICKER_PREFIX + "/";
    } else if (url.pathname.startsWith("/jellyfin/")) {
      const seg2 = url.pathname.split("/")[2];
      target = seg2 === MOUNT_UUID
        ? UPSTREAM + incoming // already mount-shaped
        // app API call: drop the leading /jellyfin (MOUNT already includes it)
        : UPSTREAM + env.PICKER_PREFIX + incoming.slice("/jellyfin".length);
    } else if (ROOT_PATH_RE.test(url.pathname)) {
      target = UPSTREAM + incoming;
    } else {
      target = UPSTREAM + env.PICKER_PREFIX + incoming;
    }

    const req = new Request(target, request);
    let resp;
    try {
      resp = await fetch(req);
    } catch (err) {
      return new Response("picker proxy: upstream fetch failed: " + err, { status: 502 });
    }

    const headers = new Headers(resp.headers);
    for (const h of ["Location", "Content-Location"]) {
      const v = headers.get(h);
      if (v && v.includes("/jellyfin/")) headers.set(h, stripPickerMount(v));
    }
    headers.delete("set-cookie"); // upstream-host-scoped cookies are useless to the client

    const ctype = headers.get("content-type") || "";
    if (REWRITE_TYPES.test(ctype)) {
      const body = await resp.text();
      // strip the jellyfin picker mount, then mask any remaining blob segments
      // (e.g. aiostreams configureUrl "/stremio/<uuid>/<blob>/configure")
      const cleaned = body
        .split(env.PICKER_PREFIX)
        .join("")
        .split("/" + env.PICKER_PREFIX.split("/").pop())
        .join("/picker")
        // the masked configureUrl (".../stremio/<uuid>/picker/configure") is a dead
        // link the app's Settings→Account→Configuration "Open" button uses — upstream
        // parses "picker" as the encrypted config blob → ENCRYPTION_ERROR. Point it
        // at the public configurator sign-in (UUID + password) instead.
        .replace(
          /https?:\/\/[^/"']*\/stremio\/[0-9a-f-]{36}\/picker\/configure/g,
          UPSTREAM + "/stremio/configure"
        );
      headers.set("content-length", String(new TextEncoder().encode(cleaned).length));
      headers.delete("etag"); // body changed; stale validators would serve unrewritten cache
      return new Response(cleaned, { status: resp.status, statusText: resp.statusText, headers });
    }

    return new Response(resp.body, {
      status: resp.status,
      statusText: resp.statusText,
      headers,
    });
  },
};
