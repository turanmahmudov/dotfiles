import QtQuick
import qs.Commons

// A titled block that folds. The collapsed row still shows the value, so the
// current choice reads without opening the block.
//
// The folding itself lives in Reveal.
Column {
  id: section

  property string title: ""
  property string value: ""
  property bool open: false
  property int bodySpacing: 4

  default property alias body: revealBody.content

  width: parent ? parent.width : 0
  spacing: Style.space
  topPadding: 8

  Item {
    width: parent.width
    height: Math.max(titleLabel.implicitHeight, chevron.height) + 4

    readonly property color tint: (section.open || headerArea.containsMouse) ? Theme.fg : Theme.fgDim

    Text {
      id: titleLabel
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, parent.width - chevron.width - valueLabel.width - 16)
      elide: Text.ElideRight
      text: section.title
      color: parent.tint
      font.family: Style.fontFamily
      font.pixelSize: Style.fontBody

      Behavior on color {
        ColorAnimation {
          duration: Style.animFast
        }
      }
    }

    Icon {
      id: chevron
      anchors.left: titleLabel.right
      anchors.leftMargin: 4
      anchors.verticalCenter: parent.verticalCenter
      name: "chevron-right"
      color: parent.tint
      size: Style.iconTiny
      rotation: section.open ? 90 : 0

      Behavior on rotation {
        NumberAnimation {
          duration: Style.anim
          easing.type: Easing.OutCubic
        }
      }
    }

    Text {
      id: valueLabel
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, section.width * 0.5)
      horizontalAlignment: Text.AlignRight
      elide: Text.ElideRight
      text: section.value
      color: Theme.fgDim
      font.family: Style.fontFamily
      font.pixelSize: Style.fontCaption
      opacity: (section.value.length > 0 && !section.open) ? 1 : 0

      Behavior on opacity {
        NumberAnimation {
          duration: Style.animFast
        }
      }
    }

    FocusRing {
      target: section
    }

    MouseArea {
      id: headerArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: section.open = !section.open
    }
  }

  Reveal {
    id: revealBody
    open: section.open
    bodySpacing: section.bodySpacing
  }
}
