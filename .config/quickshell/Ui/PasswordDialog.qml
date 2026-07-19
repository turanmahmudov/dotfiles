import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Services

PanelWindow {
  id: dialog

  property bool active: false
  property string layerNamespace: ""
  property string message: ""
  property string placeholder: "Password"
  property string supplementaryText: ""
  property bool supplementaryIsError: false
  property bool failed: false
  property bool responseVisible: false
  property bool inputEnabled: true
  property real shakeX: 0
  property var dialogScreen: null

  signal submitted(string response)
  signal cancelled()

  function submit() {
    dialog.submitted(pwInput.text)
  }

  function cancel() {
    dialog.cancelled()
  }

  function refocus() {
    pwInput.forceActiveFocus()
  }

  function clear() {
    pwInput.text = ""
    Qt.callLater(dialog.refocus)
  }

  function startShake() {
    shake.restart()
  }

  onActiveChanged: {
    if (active) {
      dialog.dialogScreen = Hypr.focusedScreen
      dialog.clear()
    }
  }

  visible: dialog.active
  screen: dialog.dialogScreen
  color: "transparent"
  WlrLayershell.namespace: dialog.layerNamespace
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  exclusiveZone: 0
  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.rgba(0, 0, 0, 0.5)

    MouseArea {
      anchors.fill: parent
      onClicked: dialog.refocus()
    }
  }

  Rectangle {
    id: card
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: dialog.shakeX
    width: 400
    implicitHeight: col.implicitHeight + 40
    height: implicitHeight
    radius: Style.radius
    color: Theme.alpha(Theme.bg, Style.surfaceAlpha)
    border.width: 1
    border.color: dialog.failed ? Theme.error : Theme.alpha(Theme.fg, 0.15)

    Column {
      id: col
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: 20
      spacing: 14

      Row {
        spacing: Style.spaceLoose

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          size: Style.iconLarge
          name: "lock"
          color: dialog.failed ? Theme.error : Theme.accent
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "Authentication required"
          color: Theme.fg
          font.family: Style.fontFamily
          font.pixelSize: Style.fontTitle
          font.bold: true
        }
      }

      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        text: dialog.message
        color: Theme.fgDim
        font.family: Style.fontFamily
        font.pixelSize: Style.fontTitle
      }

      Rectangle {
        width: parent.width
        height: 40
        radius: Style.radiusSmall
        color: Theme.alpha(Theme.fg, Style.cardAlpha)
        border.width: 1
        border.color: pwInput.activeFocus ? Theme.accent : Theme.alpha(Theme.fg, 0.15)

        TextInput {
          id: pwInput
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12
          verticalAlignment: TextInput.AlignVCenter
          clip: true
          color: Theme.fg
          selectionColor: Theme.alpha(Theme.accent, 0.4)
          selectedTextColor: Theme.fg
          font.family: Style.fontFamily
          font.pixelSize: Style.fontTitle
          echoMode: dialog.responseVisible ? TextInput.Normal : TextInput.Password
          passwordCharacter: "•"
          enabled: dialog.active && dialog.inputEnabled
          onAccepted: dialog.submit()
          Keys.onEscapePressed: dialog.cancel()

          Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: pwInput.text.length === 0
            text: dialog.placeholder
            color: Theme.fgDim
            font: pwInput.font
          }
        }
      }

      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        visible: text.length > 0
        text: dialog.supplementaryText
        color: dialog.supplementaryIsError ? Theme.error : Theme.fgDim
        font.family: Style.fontFamily
        font.pixelSize: Style.fontBody
      }

      Row {
        anchors.right: parent.right
        spacing: Style.space

        Rectangle {
          width: 96
          height: 34
          radius: Style.radiusSmall
          color: cancelMouse.containsMouse ? Theme.alpha(Theme.fg, 0.12) : Theme.alpha(Theme.fg, 0.06)

          Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: Theme.fg
            font.family: Style.fontFamily
            font.pixelSize: Style.fontTitle
          }

          MouseArea {
            id: cancelMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: dialog.cancel()
          }
        }

        Rectangle {
          width: 124
          height: 34
          radius: Style.radiusSmall
          color: authMouse.containsMouse ? Theme.accentAlt : Theme.accent

          Text {
            anchors.centerIn: parent
            text: "Authenticate"
            color: Theme.bg
            font.family: Style.fontFamily
            font.pixelSize: Style.fontTitle
            font.bold: true
          }

          MouseArea {
            id: authMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: dialog.submit()
          }
        }
      }
    }
  }

  SequentialAnimation {
    id: shake
    NumberAnimation {
      target: dialog
      property: "shakeX"
      to: -10
      duration: 40
    }
    NumberAnimation {
      target: dialog
      property: "shakeX"
      to: 10
      duration: 60
    }
    NumberAnimation {
      target: dialog
      property: "shakeX"
      to: 0
      duration: 50
    }
  }
}
