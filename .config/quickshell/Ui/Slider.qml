import QtQuick
import qs.Commons

Item {
  id: slider
  property real value: 0
  property real stepSize: 0.05
  // A slider inside a scrolling form must not eat the wheel, or scrolling past it
  // changes the value instead of moving the page.
  property bool wheelEnabled: true
  signal moved(real value)

  implicitHeight: 18
  implicitWidth: 160

  function setFromX(px) {
    var v = Math.max(0, Math.min(1, px / slider.width))
    slider.value = v
    slider.moved(v)
  }

  function step(dir) {
    var v = Math.max(0, Math.min(1, slider.value + dir * slider.stepSize))
    slider.value = v
    slider.moved(v)
  }

  property real shownValue: slider.value

  Behavior on shownValue {
    enabled: !area.pressed
    NumberAnimation {
      duration: Style.animFast
      easing.type: Easing.OutCubic
    }
  }

  Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width
    height: 6
    radius: 3
    color: Theme.alpha(Theme.fg, 0.15)

    Rectangle {
      width: parent.width * slider.shownValue
      height: parent.height
      radius: 3
      color: Theme.accent
    }
  }

  Rectangle {
    property real size: area.pressed ? 16 : (area.containsMouse ? 15 : 13)
    width: size
    height: size
    radius: size / 2
    color: Theme.accent
    border.width: area.pressed ? 2 : 0
    border.color: Theme.alpha(Theme.fg, 0.35)
    y: (parent.height - height) / 2
    x: Math.max(0, Math.min(slider.width - width, slider.shownValue * slider.width - width / 2))

    Behavior on size {
      NumberAnimation {
        duration: Style.animFast
        easing.type: Easing.OutCubic
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPressed: (m) => slider.setFromX(m.x)
    onPositionChanged: (m) => {
      if (pressed)
        slider.setFromX(m.x)
    }
    onWheel: (w) => {
      if (!slider.wheelEnabled) {
        w.accepted = false
        return
      }
      slider.step(w.angleDelta.y > 0 ? 1 : -1)
    }
  }
}
