pragma Singleton
import QtQuick
import Quickshell.Io

QtObject {
  id: root

  function run(command, onExited) {
    runner.createObject(root, { command: command, exitCallback: onExited || null })
  }

  property Component runner: Component {
    Process {
      id: proc
      property var exitCallback: null
      property var lines: []
      running: true
      stdout: SplitParser {
        onRead: (line) => proc.lines.push(line)
      }
      onExited: (code) => {
        if (proc.exitCallback)
          proc.exitCallback(code, proc.lines)
        Qt.callLater(proc.destroy)
      }
    }
  }
}
