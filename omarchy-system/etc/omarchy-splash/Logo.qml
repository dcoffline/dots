import QtQuick
import QtQuick.Shapes

// Custom Hemati wordmark generated from ~/.config/omarchy/branding/screensaver.txt,
// shaded into five horizontal bands from the theme's accent to match Omarchy's boot splash.
Item {
  id: logo

  property color color

  width: 810
  height: 190

  readonly property string wordmarkPath: "M8 1h2v14h8v-14h2v2h2v2h2v10h4v2h-2v2h-2v10h-2v2h-2v2h-2v-14h-8v14h-6v-14h-4v-2h2v-2h2v-10h2v-2h2z M38 1h16v8h-2v2h-2v2h-2v-8h-8v10h6v4h-6v10h8v-8h2v2h2v2h2v8h-20v-14h-4v-2h2v-2h2v-10h2v-2h2z M68 1h6v2h8v2h2v2h2v22h-2v2h-2v2h-2v-26h-6v26h-6v-26h-6v26h-2v-2h-2v-2h-2v-22h2v-2h2v-2h8z M96 1h16v28h-2v2h-2v2h-2v-12h-8v12h-6v-12h-2v-2h-2v-2h4v-12h2v-2h2z M122 1h6v4h6v2h2v8h-2v-2h-2v-2h-4v18h4v2h-2v2h-10v-2h2v-20h-2v-2h-4v-2h-2v-2h8z M142 1h2v8h1v12h-1v8h-2v2h-2v2h-2v-28h2v-2h2z M98 5v12h8v-12z"

  // Same five-step lightness and saturation curve as omarchy-theme-set-splash-icon,
  // mapped onto the wordmark's 19-row band layout (rows 0..4, 5..6, 7..10, 11..13, 14..18).
  readonly property var bands: {
    const h = color.hslHue < 0 ? 0 : color.hslHue
    const l = color.hslLightness
    const s = color.hslSaturation
    const mid = Math.max(0.45, Math.min(0.72, l))
    return [
      { start: 0, end: 5, color: Qt.hsla(h, s, Math.min(0.92, mid + (1 - mid) * 0.62), 1) },
      { start: 5, end: 7, color: Qt.hsla(h, s, Math.min(0.84, mid + (1 - mid) * 0.30), 1) },
      { start: 7, end: 11, color: Qt.hsla(h, s, mid, 1) },
      { start: 11, end: 14, color: Qt.hsla(h, s * 0.65, Math.max(0.28, mid * 0.66), 1) },
      { start: 14, end: 19, color: Qt.hsla(h, s * 0.50, Math.max(0.18, mid * 0.38), 1) }
    ]
  }

  Repeater {
    model: logo.bands

    Item {
      required property var modelData

      x: 0
      y: logo.height * modelData.start / 19
      width: logo.width
      height: logo.height * modelData.end / 19 - y
      clip: true

      Shape {
        y: -parent.y
        width: logo.width
        height: logo.height

        ShapePath {
          fillColor: modelData.color
          strokeColor: "transparent"
          fillRule: ShapePath.OddEvenFill
          scale: Qt.size(logo.width / 145, logo.height / 34)

          PathSvg {
            path: logo.wordmarkPath
          }
        }
      }
    }
  }
}
