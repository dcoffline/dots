import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "eric.memory"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property int usedPercent: 0
  property real totalGiB: 0
  property real usedGiB: 0
  property real availGiB: 0
  property real swapTotalGiB: 0
  property real swapUsedGiB: 0
  property real zramOrigGiB: 0
  property real zramComprMiB: 0
  property real zramRatio: 0

  readonly property int refreshMs: Math.max(2, Math.min(60, Number(root.setting("intervalSeconds", 5)) || 5)) * 1000
  readonly property int warningThreshold: Math.max(50, Math.min(99, Number(root.setting("warningPercent", 85)) || 85))

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function parseMeminfo(content) {
    if (!content) return
    var totalKib = 0
    var availKib = 0
    var swapTotalKib = 0
    var swapFreeKib = 0
    var lines = content.split("\n")
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i]
      if (line.indexOf("MemTotal:") === 0) totalKib = parseInt(line.slice(9), 10) || 0
      else if (line.indexOf("MemAvailable:") === 0) availKib = parseInt(line.slice(13), 10) || 0
      else if (line.indexOf("SwapTotal:") === 0) swapTotalKib = parseInt(line.slice(10), 10) || 0
      else if (line.indexOf("SwapFree:") === 0) swapFreeKib = parseInt(line.slice(9), 10) || 0
    }
    if (totalKib <= 0) return
    var usedKib = Math.max(0, totalKib - availKib)
    root.totalGiB = totalKib / 1048576
    root.availGiB = availKib / 1048576
    root.usedGiB = usedKib / 1048576
    root.usedPercent = Math.round((usedKib * 100) / totalKib)
    root.swapTotalGiB = swapTotalKib / 1048576
    root.swapUsedGiB = Math.max(0, swapTotalKib - swapFreeKib) / 1048576
  }

  function parseZram(content) {
    if (!content) return
    var parts = content.trim().split(/\s+/)
    if (parts.length < 2) return
    var origBytes = Number(parts[0]) || 0
    var comprBytes = Number(parts[1]) || 0
    root.zramOrigGiB = origBytes / 1073741824
    root.zramComprMiB = comprBytes / 1048576
    root.zramRatio = comprBytes > 0 ? (origBytes / comprBytes) : 0
  }

  function refresh() {
    meminfoFile.reload()
    zramFile.reload()
  }

  FileView {
    id: meminfoFile
    path: "/proc/meminfo"
    blockLoading: false
    watchChanges: false
    printErrors: false
    onLoaded: root.parseMeminfo(text())
  }

  FileView {
    id: zramFile
    path: "/sys/block/zram0/mm_stat"
    blockLoading: false
    watchChanges: false
    printErrors: false
    onLoaded: root.parseZram(text())
  }

  Timer {
    interval: root.refreshMs
    running: !root.underFullscreen
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  readonly property string formattedTooltip: {
    var lines = []
    if (root.totalGiB > 0) {
      lines.push(strings.t("tooltip.ram")
        .arg(Commons.I18n.formatNumber(root.usedGiB, 1))
        .arg(Commons.I18n.formatNumber(root.totalGiB, 1))
        .arg(Commons.I18n.formatNumber(root.availGiB, 1)))
    }
    if (root.zramOrigGiB > 0.01 && root.zramRatio > 0) {
      lines.push(strings.t("tooltip.zram")
        .arg(Commons.I18n.formatNumber(root.zramOrigGiB, 1))
        .arg(Commons.I18n.formatNumber(root.zramComprMiB, 0))
        .arg(Commons.I18n.formatNumber(root.zramRatio, 1)))
    } else if (root.swapTotalGiB > 0) {
      lines.push(strings.t("tooltip.swap")
        .arg(Commons.I18n.formatNumber(root.swapUsedGiB, 1))
        .arg(Commons.I18n.formatNumber(root.swapTotalGiB, 1)))
    }
    lines.push(strings.t("tooltip.action"))
    return lines.join("\n")
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.vertical
      ? Commons.I18n.formatNumber(root.usedPercent) + "%"
      : "\u{F035B} " + Commons.I18n.formatNumber(root.usedPercent) + "%"
    active: root.usedPercent >= root.warningThreshold
    tooltipText: root.formattedTooltip
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.refresh()
      } else if (root.bar) {
        root.bar.run("omarchy-launch-or-focus-tui btop")
      }
    }
  }
}
