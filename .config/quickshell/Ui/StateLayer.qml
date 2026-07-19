import QtQuick
import qs.Commons

MouseArea {
  id: root

  property color tint: Theme.fg
  property real radius: Style.radiusSmall
  property real topLeftRadius: root.radius
  property real topRightRadius: root.radius
  property real bottomLeftRadius: root.radius
  property real bottomRightRadius: root.radius
  property bool showsLayer: true
  readonly property bool hovered: root.containsMouse

  anchors.fill: parent
  hoverEnabled: root.enabled
  cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

  Rectangle {
    anchors.fill: parent
    topLeftRadius: root.topLeftRadius
    topRightRadius: root.topRightRadius
    bottomLeftRadius: root.bottomLeftRadius
    bottomRightRadius: root.bottomRightRadius
    color: root.tint
    opacity: (!root.showsLayer || !root.enabled) ? 0
      : (root.pressed ? Style.statePressAlpha : (root.containsMouse ? Style.stateHoverAlpha : 0))

    Behavior on opacity {
      NumberAnimation {
        duration: Style.animFast
        easing.type: Easing.OutCubic
      }
    }
  }
}
