pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import Quickshell.Services.Pipewire

QtObject {
  id: root

  readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []

  // media.class is only populated for bound objects, so track the handful of
  // device-side video nodes rather than every node in the graph.
  readonly property var videoNodes: {
    var out = []
    for (var i = 0; i < nodes.length; i++)
      if (nodes[i] && !nodes[i].audio && !nodes[i].isStream)
        out.push(nodes[i])
    return out
  }

  property PwObjectTracker videoTracker: PwObjectTracker {
    objects: root.videoNodes
  }

  readonly property bool mic: {
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i]
      if (n && n.isStream && !n.isSink && n.audio)
        return true
    }
    return false
  }

  readonly property bool screen: {
    for (var i = 0; i < videoNodes.length; i++) {
      var n = videoNodes[i]
      if (!n || !n.properties)
        continue
      if (String(n.properties["media.class"] || "") !== "Video/Source")
        continue
      if (/xdg-desktop-portal|xdpw|screencast/i.test(String(n.properties["node.name"] || n.name || "")))
        return true
    }
    return false
  }

  property bool cam: false

  property Process camEvents: Process {
    command: [Quickshell.env("HOME") + "/.local/bin/camera-watch"]
    running: true
    stdout: SplitParser {
      onRead: (line) => root.cam = line.trim() === "1"
    }
    onExited: camEventsRestart.scheduleRestart()
  }

  property RestartTimer camEventsRestart: RestartTimer {
    onRestartRequested: root.camEvents.running = true
  }
}
