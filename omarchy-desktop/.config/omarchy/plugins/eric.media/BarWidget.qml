import QtQuick
import Quickshell
import qs.Ui
import qs.Commons
import qs.Commons as Commons

BarWidget {
  id: root
  moduleName: "omarchy.media"

  readonly property var mediaService: bar?.shell?.firstPartyServiceFor("omarchy.media")
  readonly property var activePlayer: mediaService ? mediaService.activePlayer : null
  readonly property var sourcePlayers: mediaService ? mediaService.sourcePlayers : []

  property bool hasMedia: activePlayer !== null && (!!activePlayer.trackTitle || !!activePlayer.trackArtist)
  property bool isPlaying: !!activePlayer && !!activePlayer.isPlaying
  readonly property string playIcon: isPlaying ? "󰏤" : "󰐊"
  property string title: activePlayer ? (activePlayer.trackTitle || "") : ""
  property string artist: activePlayer ? (activePlayer.trackArtist || "") : ""

  readonly property color barFg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property color popupForeground: root.bar ? root.bar.foreground : Commons.Color.foreground
  readonly property string popupFontFamily: root.bar ? root.bar.fontFamily : Style.font.family

  property bool showTitle: true
  property real maxLabelWidth: 180
  property bool popupOpen: false
  readonly property bool acceptsUnderFullscreen: true
  readonly property bool scrolling: scrollAnim.running
  readonly property string tooltipLabel: root.hasMedia ? (root.title + (root.artist ? " — " + root.artist : "")) : ""

  readonly property var appEntry: activePlayer && activePlayer.desktopEntry ? DesktopEntries.byId(activePlayer.desktopEntry) : null
  readonly property string appName: appEntry && appEntry.name ? appEntry.name
    : (activePlayer ? (activePlayer.identity || activePlayer.desktopEntry || "") : "")
  readonly property string appIcon: {
    if (!popup.visible) return ""
    if (appEntry && appEntry.icon) {
      var themed = Quickshell.iconPath(appEntry.icon, true)
      if (themed) return themed
    }
    if (activePlayer && activePlayer.desktopEntry) return Quickshell.iconPath(activePlayer.desktopEntry, true) || ""
    return ""
  }

  readonly property bool hasLength: !!activePlayer && !!activePlayer.lengthSupported && activePlayer.length > 0
  readonly property bool hasPosition: !!activePlayer && !!activePlayer.positionSupported
  readonly property real trackLength: hasLength ? activePlayer.length : 0
  readonly property real trackPosition: {
    if (!activePlayer || !activePlayer.positionSupported) return 0
    var pos = Number(activePlayer.position)
    if (!isFinite(pos) || pos < 0) return 0
    return trackLength > 0 ? Math.min(pos, trackLength) : pos
  }

  function formatTime(seconds) {
    var total = isFinite(seconds) && seconds > 0 ? Math.floor(seconds) : 0
    var h = Math.floor(total / 3600)
    var m = Math.floor((total % 3600) / 60)
    var s = total % 60
    var mm = h > 0 && m < 10 ? "0" + m : String(m)
    var ss = s < 10 ? "0" + s : String(s)
    return h > 0 ? h + ":" + mm + ":" + ss : mm + ":" + ss
  }

  function close() { popupOpen = false }

  function handlePress(mouseButton) {
    if (mouseButton === Qt.MiddleButton) {
      root.showTitle = !root.showTitle
      return
    }
    if (!root.activePlayer) return
    if (mouseButton === Qt.RightButton) {
      if (root.mediaService) root.mediaService.runAction("playPause", false)
    } else {
      root.popupOpen = !root.popupOpen
    }
  }

  function handleWheel(delta) {
    if (!root.activePlayer || !root.mediaService) return
    if (delta > 0) root.mediaService.runAction("previous", false)
    else if (delta < 0) root.mediaService.runAction("next", false)
  }

  visible: hasMedia
  implicitWidth: hasMedia ? (row.implicitWidth + (scrollClip.visible ? Style.space(6) : 0)) : 0
  implicitHeight: hasMedia ? button.implicitHeight : 0

  Row {
    id: row
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(2)

    BarIconButton {
      id: button
      anchors.verticalCenter: parent.verticalCenter
      bar: root.bar
      text: root.playIcon
      dimmed: !root.isPlaying
      tooltipText: root.tooltipLabel
      onPressed: function(mouseButton) { root.handlePress(mouseButton) }
      onWheelMoved: function(delta) { root.handleWheel(delta) }
    }

    Item {
      id: scrollClip
      width: Math.min(root.maxLabelWidth, labelText.implicitWidth)
      height: root.barSize
      clip: true
      anchors.verticalCenter: parent.verticalCenter
      visible: root.showTitle && (!root.bar || !root.bar.vertical) && root.title !== ""

      Text {
        id: labelText
        textFormat: Text.PlainText
        text: root.title + (root.artist ? "  ·  " + root.artist : "")
        color: root.barFg
        font.family: root.popupFontFamily
        font.pixelSize: Style.font.body
        anchors.verticalCenter: parent.verticalCenter

        property bool needsScroll: implicitWidth > scrollClip.width

        // Only runs when the title crawl is toggled on and the bar is visible.
        NumberAnimation on x {
          id: scrollAnim
          running: scrollClip.visible && labelText.needsScroll && root.isPlaying && root.visible && !!root.bar && !root.bar.barHidden && !root.underFullscreen && !root.bar.sessionLocked && !root.popupOpen && !root.bar.vertical && !Style.reduceMotion
          onRunningChanged: if (!running) labelText.x = 0
          loops: Animation.Infinite
          duration: Style.duration(Math.max(6000, labelText.implicitWidth * 25))
          from: scrollClip.width
          to: -labelText.implicitWidth
          easing.type: Easing.Linear
        }
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: function(mouse) { root.handlePress(mouse.button) }
        onWheel: function(wheel) { root.handleWheel(wheel.angleDelta.y) }
        onEntered: if (root.bar) root.bar.showTooltip(root, root.tooltipLabel)
        onExited: if (root.bar) root.bar.hideTooltip(root)
      }
    }
  }

  // MPRIS only pushes position on seeks/track changes; nudge the binding once
  // a second only while the popup is open and playing so the seek bar advances.
  Timer {
    id: positionTimer
    interval: 1000
    repeat: true
    running: root.popupOpen && root.isPlaying && root.hasPosition
    triggeredOnStart: true
    onTriggered: if (root.activePlayer) root.activePlayer.positionChanged()
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(340))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      anchors.fill: parent
      spacing: Style.space(10)

      Row {
        width: parent.width
        spacing: Style.space(8)
        visible: root.appName !== ""

        Item {
          width: Style.space(18)
          height: Style.space(18)
          anchors.verticalCenter: parent.verticalCenter

          Image {
            id: appIconImage
            anchors.fill: parent
            source: root.appIcon
            visible: root.appIcon !== "" && status === Image.Ready
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            cache: false
            sourceSize: Qt.size(width * 2, height * 2)
          }

          Text {
            textFormat: Text.PlainText
            anchors.centerIn: parent
            visible: appIconImage.status !== Image.Ready
            text: "󰝚"
            color: Qt.darker(root.popupForeground, 1.3)
            font.family: root.popupFontFamily
            font.pixelSize: Style.font.body
          }
        }

        Text {
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          text: root.appName
          color: Qt.darker(root.popupForeground, 1.3)
          font.family: root.popupFontFamily
          font.pixelSize: Style.font.bodySmall
          elide: Text.ElideRight
          width: parent.width - Style.space(26)
        }
      }

      Row {
        spacing: Style.space(10)
        width: parent.width

        BorderSurface {
          width: Style.space(64)
          height: Style.space(64)
          radius: Style.spacing.labelGap
          color: Style.normalFillFor(root.popupForeground, Commons.Color.accent)
          borderSpec: Border.controlSpec("normal", root.popupForeground, Commons.Color.accent)

          // Decode the art at the size it is drawn, and only while the popup
          // is visible. The popup is built on every monitor at startup, so
          // loading art eagerly would fetch, decode, and cache every track
          // even when the popup is never opened.
          SizedImage {
            id: albumArt
            anchors.fill: parent
            anchors.margins: Style.space(2)
            crop: true
            cache: false
            url: popup.visible && root.activePlayer && root.activePlayer.trackArtUrl ? root.activePlayer.trackArtUrl : ""
            visible: String(url) !== ""
          }

          Text {
            textFormat: Text.PlainText
            anchors.centerIn: parent
            visible: albumArt.status !== Image.Ready
            text: "󰝚"
            color: root.popupForeground
            font.family: root.popupFontFamily
            font.pixelSize: Style.font.displayLarge
          }
        }

        Column {
          spacing: Style.space(4)
          width: parent.width - Style.space(74)

          Text {
            textFormat: Text.PlainText
            text: root.title || I18n.t("media.nothingPlaying")
            color: root.popupForeground
            font.family: root.popupFontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
            elide: Text.ElideRight
            width: parent.width
          }

          Text {
            textFormat: Text.PlainText
            text: root.artist
            color: Qt.darker(root.popupForeground, 1.3)
            font.family: root.popupFontFamily
            font.pixelSize: Style.font.bodySmall
            elide: Text.ElideRight
            width: parent.width
            visible: text !== ""
          }

          Text {
            textFormat: Text.PlainText
            text: root.activePlayer && root.activePlayer.trackAlbum ? root.activePlayer.trackAlbum : ""
            color: Qt.darker(root.popupForeground, 1.6)
            font.family: root.popupFontFamily
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
            width: parent.width
            visible: text !== ""
          }
        }
      }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(6)
        // Transport controls keep previous, play, next in every language,
        // matching their glyphs; media controls are not mirrored.
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true

        Button {
          iconText: "󰒮"
          foreground: root.popupForeground
          horizontalPadding: Style.spacing.controlPaddingX
          verticalPadding: Style.spacing.controlPaddingY
          enabled: root.activePlayer && root.activePlayer.canGoPrevious
          opacity: enabled ? 1.0 : 0.4
          onClicked: if (root.mediaService) root.mediaService.runAction("previous", false, root.mediaService.playerKey(root.activePlayer))
        }

        Button {
          iconText: root.activePlayer && root.activePlayer.isPlaying ? "󰏤" : "󰐊"
          foreground: root.popupForeground
          horizontalPadding: Style.spacing.panelGap
          verticalPadding: Style.spacing.controlPaddingY
          iconSize: Style.font.iconLarge
          enabled: root.activePlayer && (root.activePlayer.canTogglePlaying || root.activePlayer.canPlay || root.activePlayer.canPause)
          opacity: enabled ? 1.0 : 0.4
          onClicked: if (root.mediaService) root.mediaService.runAction("playPause", false, root.mediaService.playerKey(root.activePlayer))
        }

        Button {
          iconText: "󰒭"
          foreground: root.popupForeground
          horizontalPadding: Style.spacing.controlPaddingX
          verticalPadding: Style.spacing.controlPaddingY
          enabled: root.activePlayer && root.activePlayer.canGoNext
          opacity: enabled ? 1.0 : 0.4
          onClicked: if (root.mediaService) root.mediaService.runAction("next", false, root.mediaService.playerKey(root.activePlayer))
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)
        visible: root.hasLength
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true

        Text {
          id: elapsed
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          text: root.formatTime(seek.dragging ? seek.liveValue : root.trackPosition)
          color: Qt.darker(root.popupForeground, 1.3)
          font.family: root.popupFontFamily
          font.pixelSize: Style.font.caption
          width: Style.space(40)
        }

        PanelSlider {
          id: seek
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - elapsed.width - total.width - parent.spacing * 2
          bar: root.bar
          minimum: 0
          maximum: Math.max(1, root.trackLength)
          step: 1
          value: root.trackPosition
          enabled: !!root.activePlayer && !!root.activePlayer.canSeek
          opacity: enabled ? 1.0 : 0.55
          onReleased: function(v) {
            if (root.activePlayer && root.activePlayer.canSeek) root.activePlayer.position = v
          }
        }

        Text {
          id: total
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          text: root.formatTime(root.trackLength)
          color: Qt.darker(root.popupForeground, 1.3)
          font.family: root.popupFontFamily
          font.pixelSize: Style.font.caption
          width: Style.space(40)
          horizontalAlignment: Text.AlignRight
        }
      }

      PanelSeparator {
        visible: root.sourcePlayers.length > 1
        foreground: root.popupForeground
      }

      Column {
        id: sourceList
        visible: root.sourcePlayers.length > 1
        width: parent.width
        spacing: Style.space(4)

        Repeater {
          model: root.sourcePlayers

          BorderSurface {
            id: sourceRow
            required property var modelData

            readonly property var player: modelData
            readonly property bool selected: root.activePlayer && player
              && root.mediaService.playerKey(root.activePlayer) === root.mediaService.playerKey(player)
            readonly property string sourceTitle: player ? (player.trackTitle || player.identity || player.desktopEntry || I18n.t("media.mediaSource")) : I18n.t("media.mediaSource")
            readonly property string sourceDetail: player && player.trackArtist ? player.trackArtist : (player && player.identity ? player.identity : "")

            width: sourceList.width
            height: sourceInner.implicitHeight + Style.space(10)
            radius: Style.spacing.labelGap
            color: selected ? Style.selectedFillFor(root.popupForeground, Commons.Color.accent) : "transparent"
            borderSpec: selected ? Border.controlSpec("normal", root.popupForeground, Commons.Color.accent) : Border.none()

            Row {
              id: sourceInner
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: sourceRow.borderLeft + Style.space(8)
              anchors.rightMargin: sourceRow.borderRight + Style.space(8)
              spacing: Style.space(8)

              Text {
                textFormat: Text.PlainText
                text: sourceRow.player && sourceRow.player.isPlaying ? "󰏤" : "󰐊"
                color: root.popupForeground
                font.family: root.popupFontFamily
                font.pixelSize: Style.font.body
                width: Style.space(18)
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
              }

              Column {
                width: parent.width - Style.space(26)
                spacing: Style.space(1)
                anchors.verticalCenter: parent.verticalCenter

                Text {
                  textFormat: Text.PlainText
                  text: sourceRow.sourceTitle
                  color: root.popupForeground
                  font.family: root.popupFontFamily
                  font.pixelSize: Style.font.bodySmall
                  font.bold: sourceRow.selected
                  elide: Text.ElideRight
                  width: parent.width
                }

                Text {
                  textFormat: Text.PlainText
                  text: sourceRow.sourceDetail
                  color: Qt.darker(root.popupForeground, 1.5)
                  font.family: root.popupFontFamily
                  font.pixelSize: Style.font.caption
                  elide: Text.ElideRight
                  width: parent.width
                  visible: text !== ""
                }
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: if (root.mediaService) root.mediaService.selectPlayer(root.mediaService.playerKey(sourceRow.player))
            }
          }
        }
      }
    }
  }
}
