import QtQuick
import qs.Commons

Rectangle {
  id: root
  property string label: ""
  signal clicked()

  activeFocusOnTab: true
  Keys.onReturnPressed: root.clicked()
  Keys.onEnterPressed: root.clicked()
  Keys.onSpacePressed: root.clicked()

  width: parent ? parent.width : implicitWidth
  implicitHeight: 36
  height: implicitHeight
  radius: Style.radiusSmall
  color: Theme.alpha(Theme.fg, Style.cardAlpha)
  border.width: 1
  border.color: Theme.alpha(Theme.fg, Style.cardBorderAlpha)

  Text {
    anchors.centerIn: parent
    text: root.label
    color: Theme.fg
    font.family: Style.fontFamily
    font.pixelSize: Style.fontBody
  }

  FocusRing {}

  StateLayer {
    onClicked: root.clicked()
  }
}
