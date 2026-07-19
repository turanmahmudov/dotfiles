import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Services

PanelWindow {
  id: osd

  property string iconName: ""
  property real level: 0
  property string message: ""
  property bool ready: false

  screen: Hypr.focusedScreen
  color: "transparent"
  WlrLayershell.namespace: "quickshell-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  anchors.bottom: true
  margins.bottom: 90
  exclusiveZone: 0
  implicitWidth: osd.message.length > 0 ? Math.min(420, messageLabel.implicitWidth + 76) : 220
  implicitHeight: 56
  visible: false

  function show(icon, lvl) {
    if (!ready)
      return
    iconName = icon
    level = lvl
    message = ""
    visible = true
    hideTimer.interval = 1300
    hideTimer.restart()
  }

  function showMessage(icon, text) {
    if (!ready)
      return
    iconName = icon
    message = text
    visible = true
    hideTimer.interval = 2500
    hideTimer.restart()
  }

  Connections {
    target: Osd
    function onLevelRequested(iconName, level) {
      osd.show(iconName, level)
    }
    function onMessageRequested(iconName, message) {
      osd.showMessage(iconName, message)
    }
  }

  Timer {
    id: hideTimer
    interval: 1300
    onTriggered: osd.visible = false
  }

  Timer {
    interval: 1500
    running: true
    onTriggered: osd.ready = true
  }

  Rectangle {
    anchors.fill: parent
    radius: Style.radius
    color: Theme.alpha(Theme.bg, Style.surfaceAlpha)
    border.color: Theme.alpha(Theme.fg, Style.surfaceBorderAlpha)
    border.width: 1

    Row {
      anchors.fill: parent
      anchors.margins: 14
      spacing: Style.spaceLoose

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        size: Style.iconMedium
        name: osd.iconName
        color: Theme.fg
      }

      Text {
        id: messageLabel
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, parent.width - 34)
        visible: osd.message.length > 0
        elide: Text.ElideRight
        text: osd.message
        color: Theme.fg
        font.family: Style.fontFamily
        font.pixelSize: Style.fontBody
      }

      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        visible: osd.message.length === 0
        width: parent.width - 34
        height: 6
        radius: 3
        color: Theme.alpha(Theme.fg, 0.15)

        Rectangle {
          width: parent.width * Math.max(0, Math.min(1, osd.level))
          height: parent.height
          radius: 3
          color: Theme.accent
        }
      }
    }
  }
}
