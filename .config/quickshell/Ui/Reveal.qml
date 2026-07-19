import QtQuick
import qs.Commons

Item {
  id: reveal

  property bool open: false
  property int bodySpacing: 4

  default property alias content: body.data

  property bool ready: false
  property bool expanding: false
  Component.onCompleted: reveal.ready = true
  Component.onDestruction: reveal.setExpanding(false)

  function setExpanding(on) {
    if (on === reveal.expanding)
      return
    reveal.expanding = on
    Motion.expanding += on ? 1 : -1
  }

  readonly property real parentGap: (parent && parent.spacing !== undefined) ? parent.spacing : 0

  width: parent ? parent.width : 0
  // A parent column adds its spacing around every visible child. Closing to
  // minus that spacing cancels it, so the rows below end where they will stay
  // once the reveal leaves the column.
  height: reveal.open ? body.implicitHeight : -reveal.parentGap
  clip: true
  visible: reveal.open || height > 0.5 - reveal.parentGap
  opacity: reveal.open ? 1 : 0

  Behavior on height {
    enabled: reveal.ready
    NumberAnimation {
      duration: Style.animExpand
      easing.type: Easing.OutCubic
      onRunningChanged: reveal.setExpanding(running)
    }
  }

  Behavior on opacity {
    enabled: reveal.ready
    NumberAnimation {
      duration: Style.animExpand
      easing.type: Easing.OutCubic
    }
  }

  Column {
    id: body
    width: parent.width
    spacing: reveal.bodySpacing
  }
}
