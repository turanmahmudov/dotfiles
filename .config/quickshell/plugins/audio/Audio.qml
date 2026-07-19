pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import Quickshell.Services.Pipewire

QtObject {
  id: root

  readonly property PwNode sinkNode: Pipewire.defaultAudioSink
  readonly property PwNode sourceNode: Pipewire.defaultAudioSource
  readonly property bool sinkReady: sinkNode && sinkNode.ready && sinkNode.audio
  readonly property bool sourceReady: sourceNode && sourceNode.ready && sourceNode.audio

  readonly property real volume: sinkReady ? sinkNode.audio.volume : 0
  readonly property bool muted: sinkReady ? sinkNode.audio.muted : false
  readonly property real micVolume: sourceReady ? sourceNode.audio.volume : 0
  readonly property bool micMuted: sourceReady ? sourceNode.audio.muted : false

  function setVolume(v) {
    if (sinkReady)
      sinkNode.audio.volume = Math.max(0, Math.min(1, v))
  }

  property real pendingVolume: -1

  function changeVolume(delta) {
    var base = root.pendingVolume >= 0 ? root.pendingVolume : root.volume
    root.pendingVolume = Math.max(0, Math.min(1, Math.round((base + delta) * 100) / 100))
    pendingVolumeReset.restart()
    setVolume(root.pendingVolume)
  }

  property Timer pendingVolumeReset: Timer {
    interval: 500
    onTriggered: root.pendingVolume = -1
  }

  function toggleMute() {
    if (sinkReady)
      sinkNode.audio.muted = !sinkNode.audio.muted
  }

  property IpcHandler ipc: IpcHandler {
    target: "audio"
    function changeVolume(percent: int): string {
      root.changeVolume(percent / 100)
      return String(Math.round(root.pendingVolume * 100))
    }
    function toggleMute(): string {
      root.toggleMute()
      return root.muted ? "muted" : "unmuted"
    }
    function toggleMicMute(): string {
      root.toggleMicMute()
      return root.micMuted ? "muted" : "unmuted"
    }
  }

  function setMicVolume(v) {
    if (sourceReady)
      sourceNode.audio.volume = Math.max(0, Math.min(1, v))
  }

  function toggleMicMute() {
    if (sourceReady)
      sourceNode.audio.muted = !sourceNode.audio.muted
  }

  function setDefaultSink(node) {
    if (node)
      Pipewire.preferredDefaultAudioSink = node
  }

  function setDefaultSource(node) {
    if (node)
      Pipewire.preferredDefaultAudioSource = node
  }

  // Evaluated once per Pipewire change and shared by every consumer. Calling
  // the filters from each binding instead rebuilds the lists per call site, and
  // a new array tears down and recreates every delegate that reads it.
  readonly property var sinks: root.filterNodes(true)
  readonly property var sources: root.filterNodes(false)
  readonly property var playbackStreams: root.filterStreams("Stream/Output/Audio")
  readonly property var recordStreams: root.filterStreams("Stream/Input/Audio")

  function filterStreams(mediaClass) {
    var out = []
    var nodes = Pipewire.nodes ? Pipewire.nodes.values : []
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i]
      if (n && n.audio && n.isStream && root.nodeProperty(n, "media.class") === mediaClass)
        out.push(n)
    }
    return out
  }

  function nodeProperty(node, key) {
    var props = node ? node.properties : null
    return (props && props[key] !== undefined) ? String(props[key]) : ""
  }

  function resolveStreamLabel(node) {
    var name = root.nodeProperty(node, "application.name")
    if (name.length === 0)
      name = root.nodeProperty(node, "application.process.binary")
    if (name.length === 0)
      name = node ? String(node.name || "") : ""
    return name.length > 0 ? name : "Stream"
  }

  function resolveStreamTitle(node) {
    return root.nodeProperty(node, "media.name")
  }

  // A stream carries no target of its own; the link to the device is what says
  // where it plays or records.
  function resolveStreamDevice(node) {
    if (!node)
      return null
    var groups = Pipewire.linkGroups ? Pipewire.linkGroups.values : []
    for (var i = 0; i < groups.length; i++) {
      var g = groups[i]
      if (g.source && node.id === g.source.id)
        return g.target
      if (g.target && node.id === g.target.id)
        return g.source
    }
    return null
  }

  function moveStream(node, device) {
    var serial = root.nodeProperty(node, "object.serial")
    if (!device || serial.length === 0)
      return
    var verb = node.isSink ? "move-sink-input" : "move-source-output"
    Quickshell.execDetached(["pactl", verb, serial, String(device.name)])
  }

  function filterNodes(wantSink) {
    var out = []
    var nodes = Pipewire.nodes ? Pipewire.nodes.values : []
    var current = wantSink ? root.sinkNode : root.sourceNode
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i]
      if (!n || !n.audio || n.isStream !== false || n.isSink !== wantSink)
        continue
      if (root.unavailableNodes[n.name] && !(current && current.id === n.id))
        continue
      out.push(n)
    }
    return out
  }

  property var unavailableNodes: ({})

  function refreshPorts() {
    portsRefresh.restart()
  }

  function parseUnavailableNodes(text) {
    var out = ({})
    var lines = text.split("\n")
    for (var i = 0; i < lines.length; i++) {
      var list
      try {
        list = JSON.parse(lines[i])
      } catch (e) {
        continue
      }
      for (var j = 0; j < list.length; j++) {
        var device = list[j]
        var ports = device.ports || []
        for (var k = 0; k < ports.length; k++)
          if (ports[k].name === device.active_port && ports[k].availability === "not available")
            out[device.name] = true
      }
    }
    return out
  }

  property Process portsProc: Process {
    command: ["sh", "-c", "pactl -f json list sinks; echo; pactl -f json list sources"]
    stdout: StdioCollector {
      onStreamFinished: {
        var next = root.parseUnavailableNodes(text)
        if (JSON.stringify(next) !== JSON.stringify(root.unavailableNodes))
          root.unavailableNodes = next
      }
    }
  }

  property Timer portsRefresh: Timer {
    interval: 200
    onTriggered: root.portsProc.running = true
  }

  property var cards: []

  signal profileChanged(string cardLabel, string profileLabel)

  function announceProfileChanges(previous, next) {
    for (var i = 0; i < next.length; i++) {
      for (var j = 0; j < previous.length; j++) {
        if (previous[j].name !== next[i].name || previous[j].activeProfile === next[i].activeProfile)
          continue
        var label = next[i].activeProfile
        for (var k = 0; k < next[i].profiles.length; k++)
          if (next[i].profiles[k].name === next[i].activeProfile)
            label = next[i].profiles[k].label
        root.profileChanged(next[i].label, label)
      }
    }
  }

  function setCardProfile(card, profile) {
    if (card && profile)
      Quickshell.execDetached(["pactl", "set-card-profile", card.name, profile.name])
  }

  function refreshCards() {
    cardsRefresh.restart()
  }

  function parseCards(text) {
    var out = []
    var list
    try {
      list = JSON.parse(text)
    } catch (e) {
      return out
    }
    for (var i = 0; i < list.length; i++) {
      var card = list[i]
      var profiles = []
      for (var key in card.profiles) {
        var profile = card.profiles[key]
        if (profile.available)
          profiles.push({ name: key, label: profile.description || key, priority: profile.priority || 0 })
      }
      profiles.sort(function (a, b) { return b.priority - a.priority })
      var props = card.properties || {}
      out.push({
        name: card.name,
        label: props["device.description"] || card.name,
        activeProfile: card.active_profile,
        profiles: profiles
      })
    }
    return out
  }

  property Process cardsProc: Process {
    command: ["pactl", "-f", "json", "list", "cards"]
    stdout: StdioCollector {
      onStreamFinished: {
        var next = root.parseCards(text)
        root.announceProfileChanges(root.cards, next)
        root.cards = next
      }
    }
  }

  property Timer cardsRefresh: Timer {
    interval: 200
    onTriggered: root.cardsProc.running = true
  }

  property Process cardEvents: Process {
    command: ["pactl", "subscribe"]
    running: true
    stdout: SplitParser {
      onRead: (line) => {
        if (line.indexOf(" on card ") >= 0) {
          root.refreshCards()
          root.refreshPorts()
        } else if (/'(new|remove)' on (sink|source) #/.test(line)) {
          root.refreshPorts()
        }
      }
    }
    onExited: cardEventsRestart.scheduleRestart()
  }

  property RestartTimer cardEventsRestart: RestartTimer {
    onRestartRequested: {
      root.cardEvents.running = true
      root.refreshCards()
      root.refreshPorts()
    }
  }

  Component.onCompleted: {
    root.refreshCards()
    root.refreshPorts()
  }

  property PwObjectTracker tracker: PwObjectTracker {
    objects: {
      var arr = []
      if (root.sinkNode)
        arr.push(root.sinkNode)
      if (root.sourceNode)
        arr.push(root.sourceNode)
      var nodes = Pipewire.nodes ? Pipewire.nodes.values : []
      for (var i = 0; i < nodes.length; i++)
        if (nodes[i] && nodes[i].audio && nodes[i].isStream)
          arr.push(nodes[i])
      return arr
    }
  }
}
