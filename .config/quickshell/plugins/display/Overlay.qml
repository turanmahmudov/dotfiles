import QtQuick
import qs.Services

Item {
  id: overlayRoot

  Component.onCompleted: {
    Brightness.value
    NightLight.enabled
  }

  Connections {
    target: Brightness
    function onValueChanged() {
      Osd.showLevel("sun", Brightness.value / 100)
    }
    function onKbdLevelChanged() {
      Osd.showLevel("keyboard", Brightness.kbdLevel)
    }
  }

  ModePicker {}
}
