pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
  id: root

  readonly property string home: Quickshell.env("HOME")
  property int count: 0
  property int securityCount: 0
  property bool checkFailed: false
  readonly property bool hasUpdates: count > 0
  readonly property string tooltip: {
    if (checkFailed)
      return "Update check failed"
    if (count > 0)
      return count + " updates available (" + securityCount + " security)"
    return "System up to date"
  }

  function refresh() {
    proc.running = true
  }

  function parse(out) {
    var match = String(out || "").trim().match(/^(\d+) (\d+)$/)
    if (!match) {
      root.checkFailed = true
      return
    }
    root.count = parseInt(match[1])
    root.securityCount = parseInt(match[2])
    root.checkFailed = false
  }

  property Process proc: Process {
    command: [root.home + "/.local/bin/apt-updates"]
    stdout: StdioCollector {
      onStreamFinished: root.parse(text)
    }
  }

  property Timer poll: Timer {
    interval: 3600000
    running: true
    repeat: true
    onTriggered: root.proc.running = true
  }

  Component.onCompleted: proc.running = true
}
