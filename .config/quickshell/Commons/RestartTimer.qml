import QtQuick

Timer {
  id: timer

  property int minInterval: 3000
  property int maxInterval: 60000
  property int stableAfter: 30000
  property real lastStart: 0

  signal restartRequested()

  function scheduleRestart() {
    if (Date.now() - timer.lastStart > timer.stableAfter)
      timer.interval = timer.minInterval
    timer.start()
  }

  interval: minInterval
  onTriggered: {
    timer.lastStart = Date.now()
    timer.interval = Math.min(timer.interval * 2, timer.maxInterval)
    timer.restartRequested()
  }
}
