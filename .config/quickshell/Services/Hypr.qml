pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

QtObject {
  id: root

  readonly property var toplevels: Hyprland.toplevels
  readonly property var workspaces: Hyprland.workspaces
  readonly property var monitors: Hyprland.monitors
  readonly property var focusedMonitor: Hyprland.focusedMonitor
  readonly property var focusedWorkspace: Hyprland.focusedWorkspace

  // The ShellScreen the compositor considers focused, for windows that should
  // follow the user rather than sit on the primary output.
  readonly property var focusedScreen: {
    var name = Hyprland.focusedMonitor ? String(Hyprland.focusedMonitor.name) : ""
    var screens = Quickshell.screens
    for (var i = 0; i < screens.length; i++)
      if (screens[i].name === name)
        return screens[i]
    return screens.length > 0 ? screens[0] : null
  }

  property string kbLayoutFull: ""
  property string kbLayout: "??"
  property int revision: 0

  function focusWorkspace(selector) {
    var target = (typeof selector === "number") ? String(selector) : "\"" + String(selector) + "\""
    Hyprland.dispatch("hl.dsp.focus({ workspace = " + target + " })")
  }

  function toggleSpecialWorkspace(key) {
    Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"" + String(key || "special") + "\")")
  }

  function monitorFor(screen) {
    return Hyprland.monitorFor(screen)
  }

  function refreshToplevels() {
    Hyprland.refreshToplevels()
  }

  function refreshWorkspaces() {
    Hyprland.refreshWorkspaces()
  }

  function refreshMonitors() {
    Hyprland.refreshMonitors()
  }

  function isSpecialName(name) {
    return String(name || "").indexOf("special:") === 0
  }

  function specialKey(name) {
    var n = String(name || "")
    if (n.indexOf("special:") === 0)
      return n.substring(8)
    return n.length > 0 ? n : "special"
  }

  function activeSpecialName(monitor) {
    if (!monitor)
      return ""
    var ipc = monitor.lastIpcObject
    if (ipc && ipc.specialWorkspace && ipc.specialWorkspace.name)
      return String(ipc.specialWorkspace.name)
    var sw = monitor.specialWorkspace
    if (sw && sw.name)
      return String(sw.name)
    return ""
  }

  function hasFullscreen() {
    var mons = Hyprland.monitors ? Hyprland.monitors.values : []
    for (var i = 0; i < mons.length; i++) {
      var m = mons[i]
      if (!m || !m.activeWorkspace)
        continue
      var tls = m.activeWorkspace.toplevels ? m.activeWorkspace.toplevels.values : []
      for (var j = 0; j < tls.length; j++) {
        var t = tls[j]
        if (!t)
          continue
        var ipc = t.lastIpcObject
        if (ipc && ipc.fullscreen > 1)
          return true
        if (t.fullscreen && t.fullscreen !== 0)
          return true
      }
    }
    return false
  }

  function toplevelClass(t) {
    if (!t)
      return ""
    var ipc = t.lastIpcObject
    if (ipc && ipc.class)
      return String(ipc.class)
    if (t.wayland && t.wayland.appId)
      return String(t.wayland.appId)
    return ""
  }

  function windowsByWorkspace() {
    var tls = Hyprland.toplevels ? Hyprland.toplevels.values : []
    var m = ({})
    for (var i = 0; i < tls.length; i++) {
      var t = tls[i]
      if (!t || !t.workspace)
        continue
      var id = String(t.workspace.id)
      var cls = root.toplevelClass(t)
      if (!cls)
        continue
      if (!m[id])
        m[id] = ({})
      m[id][cls] = true
    }
    return m
  }

  function urgentWorkspaceIds() {
    var tls = Hyprland.toplevels ? Hyprland.toplevels.values : []
    var out = ({})
    for (var i = 0; i < tls.length; i++) {
      var t = tls[i]
      if (t && t.urgent && t.workspace)
        out[t.workspace.id] = true
    }
    return out
  }

  function parseKeyboard(text) {
    var devices
    try {
      devices = JSON.parse(text)
    } catch (e) {
      return
    }
    var keyboards = devices.keyboards || []
    for (var i = 0; i < keyboards.length; i++) {
      var keyboard = keyboards[i]
      if (!keyboard.main)
        continue
      var codes = String(keyboard.layout || "").split(",")
      var code = codes[keyboard.active_layout_index] || codes[0] || ""
      root.kbLayoutFull = String(keyboard.active_keymap || "")
      root.kbLayout = code.length > 0 ? code.trim().toUpperCase() : "??"
      return
    }
  }

  function refreshDevices() {
    kbProc.running = true
  }

  function handleEvent(event) {
    if (!event)
      return
    var n = String(event.name || "")
    if (n.indexOf("v2") === n.length - 2 && n.length > 2)
      return

    if (n === "activelayout") {
      root.refreshDevices()
      return
    }

    if (n === "windowtitle" || n === "activewindow")
      return

    if (n === "workspace" || n === "moveworkspace" || n === "activespecial" || n === "focusedmon") {
      Hyprland.refreshWorkspaces()
      Hyprland.refreshMonitors()
    } else if (n === "openwindow" || n === "closewindow" || n === "movewindow") {
      Hyprland.refreshToplevels()
      Hyprland.refreshWorkspaces()
    } else if (n.indexOf("mon") !== -1) {
      Hyprland.refreshMonitors()
    } else if (n.indexOf("workspace") !== -1) {
      Hyprland.refreshWorkspaces()
    } else if (n.indexOf("window") !== -1 || n.indexOf("group") !== -1
               || n === "pin" || n === "fullscreen" || n === "changefloatingmode" || n === "minimize") {
      Hyprland.refreshToplevels()
    }
    root.revision = root.revision + 1
  }

  property Process kbProc: Process {
    command: ["hyprctl", "-j", "devices"]
    stdout: StdioCollector {
      onStreamFinished: root.parseKeyboard(text)
    }
  }

  property Connections hyprConn: Connections {
    target: Hyprland
    function onRawEvent(event) {
      root.handleEvent(event)
    }
  }

  Component.onCompleted: root.refreshDevices()
}
