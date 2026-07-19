import QtQuick
import qs.Services

Item {
  id: overlay

  property string lastKey: ""

  readonly property string key: Network.state === "ethernet" ? "ethernet" : Network.state + ":" + Network.ssid

  onKeyChanged: {
    var previous = overlay.lastKey
    overlay.lastKey = overlay.key
    if (previous.length === 0)
      return
    if (Network.state === "ethernet")
      Osd.showMessage("cable", "Ethernet connected")
    else if (Network.state === "wifi" && Network.ssid.length > 0)
      Osd.showMessage("wifi", "Wi-Fi: " + Network.ssid)
    else if (Network.state === "disconnected")
      Osd.showMessage("wifi-off", "Disconnected")
  }

  Component.onCompleted: overlay.lastKey = overlay.key
}
