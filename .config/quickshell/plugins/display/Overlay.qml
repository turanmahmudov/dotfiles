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
      if (Brightness.ready)
        Osd.showLevel("sun", Brightness.value / 100)
    }
    function onKbdLevelChanged() {
      if (Brightness.kbdReady)
        Osd.showLevel("keyboard", Brightness.kbdLevel)
    }
  }

  ModePicker {}
}
