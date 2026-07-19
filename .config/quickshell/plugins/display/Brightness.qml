pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

QtObject {
  id: root

  property string device: "intel_backlight"
  property int maxRaw: 0
  property int raw: 0
  property bool ready: false
  readonly property int value: maxRaw > 0 ? Math.round(raw * 100 / maxRaw) : 0
  readonly property bool available: maxRaw > 0

  function setPercent(p) {
    if (root.maxRaw <= 0)
      return
    var percent = Math.max(0, Math.min(100, Math.round(p)))
    root.raw = Math.round(percent * root.maxRaw / 100)
    brightnessFile.setText(String(root.raw))
  }

  function changePercent(delta) {
    setPercent(value + delta)
  }

  property IpcHandler ipc: IpcHandler {
    target: "brightness"
    function changeBrightness(percent: int): string {
      root.changePercent(percent)
      return String(root.value)
    }
  }

  property FileView maxFile: FileView {
    path: "/sys/class/backlight/" + root.device + "/max_brightness"
    printErrors: false
    onLoaded: root.maxRaw = parseInt(text()) || 0
    onLoadFailed: root.maxRaw = 0
  }

  property FileView brightnessFile: FileView {
    path: "/sys/class/backlight/" + root.device + "/brightness"
    watchChanges: true
    atomicWrites: false
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      root.raw = parseInt(text()) || 0
      if (!root.ready)
        Qt.callLater(function () { root.ready = true })
    }
  }

  property string kbdDevice: "tpacpi::kbd_backlight"
  property int kbdRaw: 0
  property int kbdMax: 1
  property bool kbdReady: false
  readonly property real kbdLevel: kbdMax > 0 ? kbdRaw / kbdMax : 0

  property FileView kbdWatch: FileView {
    path: "/sys/class/leds/" + root.kbdDevice + "/brightness"
    watchChanges: false
    printErrors: false
    onLoaded: {
      root.kbdRaw = parseInt(text()) || 0
      if (!root.kbdReady)
        Qt.callLater(function () { root.kbdReady = true })
    }
  }

  property FileView kbdMaxFile: FileView {
    path: "/sys/class/leds/" + root.kbdDevice + "/max_brightness"
    printErrors: false
    onLoaded: root.kbdMax = parseInt(text()) || 1
  }

  property Process kbdEvents: Process {
    command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.UPower",
              "--object-path", "/org/freedesktop/UPower/KbdBacklight"]
    running: true
    stdout: SplitParser {
      onRead: (line) => {
        var match = line.match(/\.BrightnessChanged \((\d+),\)/)
        if (match)
          root.kbdRaw = parseInt(match[1])
      }
    }
    onExited: kbdEventsRestart.scheduleRestart()
  }

  property RestartTimer kbdEventsRestart: RestartTimer {
    onRestartRequested: {
      root.kbdWatch.reload()
      root.kbdEvents.running = true
    }
  }

}
