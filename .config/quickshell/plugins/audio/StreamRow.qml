import QtQuick
import qs.Commons
import qs.Ui

Item {
  id: stream

  property var node: null
  property var devices: []

  readonly property bool ready: node && node.ready && node.audio
  readonly property var device: Audio.resolveStreamDevice(stream.node)

  property bool listOpen: false

  signal listRequested(bool open)

  width: parent ? parent.width : 0
  implicitHeight: header.height + volumeLine.height + deviceList.height
  height: implicitHeight

  // The description repeats the whole controller name, which does not fit on
  // the collapsed row. The nickname is the part that names the device.
  function resolveShortDeviceLabel(node) {
    if (!node)
      return "No device"
    return node.nickname || node.description || node.name
  }

  Rectangle {
    anchors.fill: parent
    radius: Style.radiusSmall
    color: Theme.alpha(Theme.fg, Style.cardAlpha)
    border.width: 1
    border.color: Theme.alpha(Theme.fg, Style.cardBorderAlpha)
  }

  Item {
    id: header
    width: parent.width
    height: 30

    Text {
      anchors.left: parent.left
      anchors.leftMargin: 10
      anchors.right: deviceLabel.left
      anchors.rightMargin: 12
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 2
      elide: Text.ElideRight
      text: Audio.resolveStreamLabel(stream.node)
      color: Theme.fg
      font.family: Style.fontFamily
      font.pixelSize: Style.fontLabel
      font.bold: true
    }

    Text {
      id: deviceLabel
      anchors.right: chevron.left
      anchors.rightMargin: 2
      anchors.verticalCenter: chevron.verticalCenter
      width: Math.min(implicitWidth, stream.width * 0.5)
      horizontalAlignment: Text.AlignRight
      elide: Text.ElideRight
      text: stream.resolveShortDeviceLabel(stream.device)
      color: stream.listOpen ? Theme.accent : Theme.fgDim
      font.family: Style.fontFamily
      font.pixelSize: Style.fontCaption
    }

    Icon {
      id: chevron
      anchors.right: parent.right
      anchors.rightMargin: 10
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 2
      size: Style.iconTiny
      name: "chevron-right"
      color: (headerArea.containsMouse || stream.listOpen) ? Theme.accent : Theme.fgDim
      rotation: stream.listOpen ? 90 : 0

      Behavior on rotation {
        NumberAnimation {
          duration: Style.anim
          easing.type: Easing.OutCubic
        }
      }
    }

    StateLayer {
      id: headerArea
      anchors.margins: 1
      bottomLeftRadius: 0
      bottomRightRadius: 0
      onClicked: stream.listRequested(!stream.listOpen)
    }
  }

  Item {
    id: volumeLine
    y: header.height
    width: parent.width
    height: stream.ready ? 32 : 6

    Icon {
      id: volIcon
      anchors.left: parent.left
      anchors.leftMargin: 10
      anchors.verticalCenter: parent.verticalCenter
      visible: stream.ready
      name: Icons.volume(stream.ready && stream.node.audio.muted, stream.ready ? stream.node.audio.volume : 0)
      color: (stream.ready && stream.node.audio.muted) ? Theme.fgDim : Theme.fg
      size: Style.iconSmall

      StateLayer {
        anchors.margins: -4
        radius: 6
        onClicked: if (stream.ready) stream.node.audio.muted = !stream.node.audio.muted
      }
    }

    Text {
      id: volValue
      anchors.right: parent.right
      anchors.rightMargin: 10
      anchors.verticalCenter: parent.verticalCenter
      visible: stream.ready
      width: 34
      horizontalAlignment: Text.AlignRight
      text: Math.round((stream.ready ? stream.node.audio.volume : 0) * 100) + "%"
      color: Theme.fgDim
      font.family: Style.fontFamily
      font.pixelSize: Style.fontCaption
    }

    Slider {
      anchors.left: volIcon.right
      anchors.right: volValue.left
      anchors.leftMargin: 10
      anchors.rightMargin: 9
      anchors.verticalCenter: parent.verticalCenter
      visible: stream.ready
      value: stream.ready ? stream.node.audio.volume : 0
      onMoved: (v) => {
        if (stream.ready)
          stream.node.audio.volume = Math.max(0, Math.min(1, v))
      }
    }
  }

  Reveal {
    id: deviceList
    y: header.height + volumeLine.height
    open: stream.listOpen
    bodySpacing: 0

    Repeater {
      model: stream.devices

      delegate: DetailRow {
        required property var modelData
        label: stream.resolveShortDeviceLabel(modelData)
        selected: !!(stream.device && modelData && stream.device.id === modelData.id)
        onClicked: {
          Audio.moveStream(stream.node, modelData)
          stream.listRequested(false)
        }
      }
    }
  }
}
