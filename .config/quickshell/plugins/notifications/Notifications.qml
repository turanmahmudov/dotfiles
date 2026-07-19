pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.Services

QtObject {
  id: root

  property bool dnd: false
  property var mutedApps: ({})
  property var popups: []
  property int ageTick: 0
  property var arrivals: ({})

  property var list: []
  readonly property int unread: list.length

  readonly property var groups: buildGroups(list)

  function refreshList() {
    root.list = server.trackedNotifications ? server.trackedNotifications.values : []
  }

  function scheduleRefresh() {
    Qt.callLater(root.refreshList)
  }

  property Connections trackedConn: Connections {
    target: server.trackedNotifications
    function onValuesChanged() {
      root.scheduleRefresh()
    }
  }

  function resolveGroupKey(n) {
    if (!n)
      return "unknown"
    var entry = String(n.desktopEntry || "").trim()
    if (entry.length)
      return entry.toLowerCase()
    var name = String(n.appName || "").trim()
    if (name.length)
      return name.toLowerCase()
    return String(n.appIcon || n.id || "unknown").toLowerCase()
  }

  function saveArrivals() {
    StateStore.set("notifications.arrivals", root.arrivals)
  }

  function markArrival(n) {
    if (!n)
      return
    var next = Object.assign({}, root.arrivals)
    next[n.id] = Date.now()
    root.arrivals = next
    root.saveArrivals()
  }

  function forgetArrival(n) {
    if (!n || root.arrivals[n.id] === undefined)
      return
    var next = Object.assign({}, root.arrivals)
    delete next[n.id]
    root.arrivals = next
    root.saveArrivals()
  }

  function resolveArrival(n) {
    if (!n)
      return 0
    var t = arrivals[n.id]
    return t ? t : 0
  }

  // Notifications that expire on their own, or that the sending app closes,
  // never reach dismiss(), so drop their timestamps whenever the list changes.
  function pruneArrivals() {
    var alive = ({})
    for (var i = 0; i < list.length; i++)
      if (list[i])
        alive[list[i].id] = true
    var next = ({})
    var dropped = false
    for (var id in arrivals) {
      if (alive[id])
        next[id] = arrivals[id]
      else
        dropped = true
    }
    if (dropped) {
      root.arrivals = next
      root.saveArrivals()
    }
  }

  onListChanged: root.pruneArrivals()

  function formatAge(n) {
    ageTick
    var t = root.resolveArrival(n)
    if (!t)
      return ""
    var seconds = Math.floor((Date.now() - t) / 1000)
    if (seconds < 60)
      return "now"
    var minutes = Math.floor(seconds / 60)
    if (minutes < 60)
      return minutes + "m"
    var hours = Math.floor(minutes / 60)
    if (hours < 24)
      return hours + "h"
    return Math.floor(hours / 24) + "d"
  }

  function buildGroups(items) {
    var map = ({})
    var order = []
    for (var i = 0; i < items.length; i++) {
      var n = items[i]
      if (!n)
        continue
      var key = root.resolveGroupKey(n)
      if (!map[key]) {
        map[key] = {
          "key": key,
          "appName": String(n.appName || n.appIcon || "App"),
          "notifications": [],
          "latest": n,
          "count": 0,
          "arrival": 0,
          "rank": i
        }
        order.push(key)
      }
      var group = map[key]
      group.notifications.push(n)
      group.latest = n
      group.count = group.notifications.length
      group.arrival = Math.max(group.arrival, root.resolveArrival(n))
      group.rank = i
      if (n.appName)
        group.appName = String(n.appName)
    }
    var out = []
    for (var j = 0; j < order.length; j++)
      out.push(map[order[j]])
    out.sort((a, b) => (b.arrival - a.arrival) || (b.rank - a.rank))
    return out
  }

  function isMuted(key) {
    return root.mutedApps[key] !== undefined
  }

  function toggleMute(key, appName) {
    var next = Object.assign({}, root.mutedApps)
    if (next[key] !== undefined)
      delete next[key]
    else
      next[key] = appName
    root.mutedApps = next
    StateStore.set("notifications.muted", next)
  }

  function toggleDnd() {
    dnd = !dnd
    if (dnd)
      popups = []
  }

  onDndChanged: StateStore.set("notifications.dnd", root.dnd)

  Component.onCompleted: {
    root.refreshList()
    StateStore.runWhenReady(function () {
      root.dnd = StateStore.get("notifications.dnd", root.dnd)
      root.mutedApps = StateStore.get("notifications.muted", root.mutedApps)
      root.arrivals = Object.assign({}, StateStore.get("notifications.arrivals", {}), root.arrivals)
      root.pruneArrivals()
    })
  }

  property IpcHandler ipc: IpcHandler {
    target: "notifications"
    function toggleDnd(): string {
      root.toggleDnd()
      return root.dnd ? "on" : "off"
    }
    function status(): string {
      return (root.dnd ? "dnd" : "on") + " " + root.list.length
    }
    function clear(): string {
      root.clearAll()
      return "ok"
    }
  }

  function dismiss(n) {
    var alive = root.list.indexOf(n) >= 0
    removePopup(n)
    forgetArrival(n)
    if (n && alive)
      n.dismiss()
    root.scheduleRefresh()
  }

  function forgetClosed(n) {
    root.removePopup(n)
    root.forgetArrival(n)
    var next = []
    for (var i = 0; i < root.list.length; i++)
      if (root.list[i] !== n)
        next.push(root.list[i])
    root.list = next
  }

  function dismissGroup(group) {
    if (!group || !group.notifications)
      return
    var arr = group.notifications.slice()
    for (var i = 0; i < arr.length; i++)
      root.dismiss(arr[i])
  }

  function clearAll() {
    var l = list.slice()
    popups = []
    root.arrivals = ({})
    root.saveArrivals()
    for (var i = 0; i < l.length; i++)
      if (l[i])
        l[i].dismiss()
    root.scheduleRefresh()
  }

  function addPopup(n) {
    var arr = popups.slice()
    arr.push(n)
    popups = arr
  }

  function removePopup(n) {
    var arr = []
    for (var i = 0; i < popups.length; i++)
      if (popups[i] !== n)
        arr.push(popups[i])
    popups = arr
  }

  function shouldShowPopup() {
    if (dnd)
      return false
    if (Hypr.hasFullscreen())
      return false
    return true
  }

  property Timer ageTicker: Timer {
    interval: 30000
    repeat: true
    running: root.list.length > 0
    onTriggered: root.ageTick = root.ageTick + 1
  }

  property NotificationServer server: NotificationServer {
    keepOnReload: true
    actionsSupported: true
    bodySupported: true
    bodyMarkupSupported: true
    imageSupported: true

    onNotification: (n) => {
      n.tracked = true
      n.closed.connect(function () {
        root.forgetClosed(n)
      })
      root.markArrival(n)
      root.scheduleRefresh()
      if (root.shouldShowPopup() && !root.isMuted(root.resolveGroupKey(n)))
        root.addPopup(n)
    }
  }
}
