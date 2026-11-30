pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell.Bluetooth

QtObject {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool powered: !!adapter && adapter.enabled
  readonly property bool scanning: !!adapter && adapter.discovering

  readonly property var devices: {
    var all = Bluetooth.devices ? Bluetooth.devices.values : []
    var out = []
    for (var i = 0; i < all.length; i++)
      if (all[i])
        out.push(all[i])
    out.sort(function (a, b) {
      if (a.connected !== b.connected)
        return a.connected ? -1 : 1
      if (a.paired !== b.paired)
        return a.paired ? -1 : 1
      return String(a.name || "").localeCompare(String(b.name || ""))
    })
    return out
  }

  readonly property int connectedCount: {
    var n = 0
    for (var i = 0; i < devices.length; i++)
      if (devices[i].connected)
        n++
    return n
  }

  function togglePower() {
    if (adapter)
      adapter.enabled = !adapter.enabled
  }

  function scan() {
    if (!adapter || adapter.discovering)
      return
    adapter.discovering = true
    scanTimer.restart()
  }

  property var actions: ({})
  property var failures: ({})

  function activate(device) {
    if (!device || root.actions[device.address])
      return
    if (device.connected)
      root.runAction(device, "disconnect")
    else if (device.paired)
      root.runAction(device, "connect")
    else
      device.pair()
  }

  function runAction(device, verb) {
    var address = device.address
    var nextActions = Object.assign({}, root.actions)
    nextActions[address] = verb
    root.actions = nextActions
    var nextFailures = Object.assign({}, root.failures)
    delete nextFailures[address]
    root.failures = nextFailures
    actionProcess.createObject(root, { address: address, command: ["bluetoothctl", verb, address] })
  }

  function finishAction(address, code, reason) {
    var nextActions = Object.assign({}, root.actions)
    delete nextActions[address]
    root.actions = nextActions
    if (code === 0)
      return
    var nextFailures = Object.assign({}, root.failures)
    nextFailures[address] = reason.length > 0 ? reason : "Failed"
    root.failures = nextFailures
    failureClear.restart()
  }

  property Component actionProcess: Component {
    Process {
      id: proc
      property string address: ""
      property string reason: ""
      running: true
      stdout: SplitParser {
        onRead: (line) => {
          if (line.indexOf("Failed to ") === 0)
            proc.reason = line.substring(line.lastIndexOf(" ") + 1)
        }
      }
      onExited: (code) => {
        root.finishAction(proc.address, code, proc.reason)
        proc.destroy()
      }
    }
  }

  property Timer failureClear: Timer {
    interval: 8000
    onTriggered: root.failures = ({})
  }

  function toggleTrusted(device) {
    if (device)
      device.trusted = !device.trusted
  }

  function forget(device) {
    if (device)
      device.forget()
  }

  property Timer scanTimer: Timer {
    interval: 8000
    onTriggered: if (root.adapter) root.adapter.discovering = false
  }

  property IpcHandler ipc: IpcHandler {
    target: "bluetooth"
    function toggle(): string {
      root.togglePower()
      return "ok"
    }
    function scan(): string {
      root.scan()
      return "ok"
    }
  }
}
