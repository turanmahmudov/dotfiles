import QtQuick
import qs.Services

Item {
  id: overlay

  property var lastConnected: null

  readonly property var connectedNames: {
    var out = ({})
    for (var i = 0; i < Bt.devices.length; i++)
      if (Bt.devices[i].connected)
        out[Bt.devices[i].address] = Bt.devices[i].name || Bt.devices[i].address
    return out
  }

  onConnectedNamesChanged: {
    var previous = overlay.lastConnected
    overlay.lastConnected = overlay.connectedNames
    if (previous === null)
      return
    for (var address in overlay.connectedNames)
      if (!previous[address])
        Osd.showMessage("bluetooth-connected", "Connected: " + overlay.connectedNames[address])
    for (var gone in previous)
      if (!overlay.connectedNames[gone])
        Osd.showMessage("bluetooth", "Disconnected: " + previous[gone])
  }
}
