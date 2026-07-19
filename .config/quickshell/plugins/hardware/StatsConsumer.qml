import QtQuick

QtObject {
  id: consumer

  property var target: null
  property bool active: true
  property bool held: false

  function syncHold() {
    var wanted = consumer.active && consumer.target !== null
    if (wanted && !consumer.held) {
      consumer.target.acquire()
      consumer.held = true
    } else if (!wanted && consumer.held) {
      consumer.target.release()
      consumer.held = false
    }
  }

  onActiveChanged: syncHold()
  Component.onCompleted: syncHold()
  Component.onDestruction: {
    if (consumer.held)
      consumer.target.release()
  }
}
