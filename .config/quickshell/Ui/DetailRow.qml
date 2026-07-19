import QtQuick
import qs.Commons

Item {
  id: root

  property string label: ""
  property string value: ""
  property bool selected: false
  property bool hasSwitch: false
  property bool checked: false
  property bool danger: false
  property string confirmLabel: ""
  property int inset: 10

  signal clicked()

  readonly property bool armed: armTimer.running

  activeFocusOnTab: true
  Keys.onReturnPressed: root.activate()
  Keys.onEnterPressed: root.activate()
  Keys.onSpacePressed: root.activate()

  width: parent ? parent.width : implicitWidth
  implicitHeight: Style.rowHeight
  height: implicitHeight

  function activate() {
    if (root.confirmLabel.length === 0) {
      root.clicked()
      return
    }
    if (root.armed) {
      armTimer.stop()
      root.clicked()
      return
    }
    armTimer.restart()
  }

  Timer {
    id: armTimer
    interval: 3000
  }

  Rectangle {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: root.inset
    anchors.top: parent.top
    height: 1
    color: Theme.alpha(Theme.fg, Style.cardBorderAlpha)
  }

  StateLayer {
    id: area
    anchors.fill: parent
    anchors.topMargin: 3
    anchors.bottomMargin: 2
    anchors.leftMargin: 4
    anchors.rightMargin: 4
    radius: Style.radiusSmall - 2
    tint: (root.danger || root.armed) ? Theme.error : Theme.fg
    onClicked: root.activate()
  }

  Text {
    anchors.left: parent.left
    anchors.leftMargin: root.inset
    anchors.right: trailing.left
    anchors.rightMargin: Style.space
    anchors.verticalCenter: parent.verticalCenter
    elide: Text.ElideRight
    text: root.armed ? root.confirmLabel : root.label
    color: root.danger ? Theme.error : (root.selected ? Theme.accent : Theme.fg)
    font.family: Style.fontFamily
    font.pixelSize: Style.fontLabel
  }

  Row {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: 10
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.value.length > 0
      text: root.value
      color: Theme.fgDim
      font.family: Style.fontFamily
      font.pixelSize: Style.fontCaption
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.selected
      size: Style.iconSmall
      name: "check"
      color: Theme.accent
    }

    Switch {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.hasSwitch
      checked: root.checked
      onToggled: root.activate()
    }
  }

  FocusRing {}
}
