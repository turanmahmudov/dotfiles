import QtQuick
import qs.Commons
import qs.Services

Item {
  id: overlay

  property var lastSinkId: -1
  property var lastSourceId: -1
  property real deviceChangedAt: 0

  function resolveDeviceName(node) {
    return node ? (node.nickname || node.description || node.name || "Device") : ""
  }

  function isDeviceSwitch() {
    return Date.now() - overlay.deviceChangedAt < 800
  }

  Component.onCompleted: Audio.volume

  Connections {
    target: Audio
    function onVolumeChanged() {
      if (!overlay.isDeviceSwitch())
        Osd.showLevel(Icons.volume(Audio.muted, Audio.volume), Audio.volume)
    }
    function onMutedChanged() {
      if (!overlay.isDeviceSwitch())
        Osd.showLevel(Icons.volume(Audio.muted, Audio.volume), Audio.volume)
    }
    function onMicMutedChanged() {
      if (!overlay.isDeviceSwitch())
        Osd.showLevel(Audio.micMuted ? "mic-off" : "mic", Audio.micVolume)
    }
    function onSinkNodeChanged() {
      var id = Audio.sinkNode ? Audio.sinkNode.id : -1
      if (id === overlay.lastSinkId)
        return
      var first = overlay.lastSinkId === -1
      overlay.lastSinkId = id
      overlay.deviceChangedAt = Date.now()
      if (!first && Audio.sinkNode)
        Osd.showMessage(Icons.volume(false, 1), "Output: " + overlay.resolveDeviceName(Audio.sinkNode))
    }
    function onSourceNodeChanged() {
      var id = Audio.sourceNode ? Audio.sourceNode.id : -1
      if (id === overlay.lastSourceId)
        return
      var first = overlay.lastSourceId === -1
      overlay.lastSourceId = id
      overlay.deviceChangedAt = Date.now()
      if (!first && Audio.sourceNode)
        Osd.showMessage("mic", "Input: " + overlay.resolveDeviceName(Audio.sourceNode))
    }
    function onProfileChanged(cardLabel, profileLabel) {
      overlay.deviceChangedAt = Date.now()
      Osd.showMessage("sliders-horizontal", cardLabel + ": " + profileLabel)
    }
  }
}
