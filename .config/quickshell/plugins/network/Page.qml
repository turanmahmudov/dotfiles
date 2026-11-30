import QtQuick
import qs.Commons
import qs.Ui

PanelPage {
  id: panel
  title: "Wi-Fi"
  hasSwitch: true
  switchOn: Network.wifiEnabled
  onSwitchToggled: Network.toggleWifi()

  property string passwordSsid: ""
  property string passwordDraft: ""
  property string openSsid: ""

  function activate(net) {
    if (net.connected) {
      panel.openSsid = (panel.openSsid === net.name) ? "" : net.name
      return
    }
    if (net.known || !Network.isSecured(net)) {
      Network.connectKnown(net)
      return
    }
    panel.passwordDraft = ""
    panel.passwordSsid = (panel.passwordSsid === net.name) ? "" : net.name
  }

  function submitPassword(net) {
    Network.connectWithPassword(net, panel.passwordDraft)
    panel.passwordDraft = ""
    panel.passwordSsid = ""
  }

  // Scanning only while the panel is open; NetworkManager pushes updates.
  Component.onCompleted: Network.setScannerEnabled(true)
  Component.onDestruction: Network.setScannerEnabled(false)

  Row {
    width: parent.width
    spacing: Style.space
    visible: Network.state !== "wifi"

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: Style.iconLarge
      name: Icons.wifi(Network.state, Network.signalStrength)
      color: Network.state === "disconnected" ? Theme.fgDim : Theme.accent
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.spaceHair

      Text {
        text: Network.state === "ethernet" ? "Ethernet" : (Network.state === "wifi" ? Network.ssid : "Disconnected")
        color: Theme.fg
        font.family: Style.fontFamily
        font.pixelSize: Style.fontTitle
        font.bold: true
      }

      Text {
        visible: Network.ipAddress.length > 0
        text: Network.ipAddress
        color: Theme.fgDim
        font.family: Style.fontFamily
        font.pixelSize: Style.fontCaption
      }
    }
  }

  Item {
    width: parent.width
    height: netHeader.implicitHeight

    SectionHeader {
      id: netHeader
      anchors.left: parent.left
      anchors.top: parent.top
      topPadding: Network.state === "wifi" ? 0 : Style.space
      bottomPadding: 0
      text: "Networks"
    }

    Icon {
      id: netScanIcon
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      size: Style.iconSmall
      name: "refresh-cw"
      transformOrigin: Item.Center
      color: (netScan.containsMouse || Network.scanning) ? Theme.accent : Theme.fgDim

      RotationAnimator on rotation {
        running: Network.scanning
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 900
        onRunningChanged: if (!running) netScanIcon.rotation = 0
      }

      StateLayer {
        id: netScan
        anchors.margins: -6
        radius: Style.radiusSmall
        onClicked: Network.requestScan()
      }
    }
  }

  Placeholder {
    visible: netList.count === 0
    busy: Network.scanning
    text: Network.scanning ? "Scanning…" : "No networks found"
  }

  Column {
    width: parent.width
    spacing: Style.spaceTight

    Repeater {
      id: netList
      model: Network.networks

      delegate: Column {
        id: netRow
        required property var modelData
        readonly property bool secured: Network.isSecured(modelData)
        readonly property string failure: Network.failures[modelData.name] || ""
        readonly property bool open: panel.openSsid === modelData.name && modelData.known
        property bool autoconnect: Network.isAutoconnect(modelData)
        width: parent.width
        spacing: Style.spaceTight

        function refreshAutoconnect() {
          netRow.autoconnect = Network.isAutoconnect(netRow.modelData)
        }

        Connections {
          target: netRow.modelData
          function onConnectionFailed(reason) {
            Network.recordFailure(netRow.modelData, reason)
            if (Network.isPasswordFailure(reason) && Network.isSecured(netRow.modelData)) {
              panel.passwordDraft = ""
              panel.passwordSsid = netRow.modelData.name
            }
          }
        }

        Connections {
          target: Network.findSettings(netRow.modelData)
          function onSettingsChanged() {
            netRow.refreshAutoconnect()
          }
        }

        ListRow {
          iconName: Icons.wifi("wifi", Math.round(netRow.modelData.signalStrength * 100))
          label: netRow.modelData.name
          sublabel: {
            if (netRow.failure.length > 0)
              return netRow.failure
            return (netRow.modelData.connected && Network.state === "wifi") ? Network.ipAddress : ""
          }
          active: netRow.modelData.connected
          value: {
            if (netRow.modelData.stateChanging)
              return netRow.modelData.connected ? "Disconnecting…" : "Connecting…"
            if (netRow.failure.length > 0)
              return "Failed"
            if (netRow.modelData.connected)
              return "Connected"
            return netRow.modelData.known ? "Saved" : ""
          }
          valueColor: netRow.failure.length > 0 ? Theme.urgent : Theme.fgDim
          valueIconName: netRow.secured ? "lock" : ""
          valueIconColor: Theme.fgDim
          hasDetail: netRow.modelData.known
          detailOpen: netRow.open || panel.passwordSsid === netRow.modelData.name
          onClicked: panel.activate(netRow.modelData)
          onDetailRequested: {
            netRow.refreshAutoconnect()
            panel.openSsid = netRow.open ? "" : netRow.modelData.name
          }

          DetailRow {
            visible: netRow.modelData.known
            inset: 34
            label: "Auto-connect"
            hasSwitch: true
            checked: netRow.autoconnect
            onClicked: Network.setAutoconnect(netRow.modelData, !netRow.autoconnect)
          }

          DetailRow {
            visible: netRow.modelData.connected
            inset: 34
            label: "Disconnect"
            onClicked: {
              panel.openSsid = ""
              Network.disconnectWifi()
            }
          }

          DetailRow {
            visible: netRow.modelData.known
            inset: 34
            label: "Forget network"
            confirmLabel: "Click again to forget"
            danger: true
            onClicked: {
              panel.openSsid = ""
              Network.forget(netRow.modelData)
            }
          }

          Item {
            width: parent.width
            height: Style.rowHeight + 8
            visible: !netRow.modelData.known || panel.passwordSsid === netRow.modelData.name

            Rectangle {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: 34
              anchors.top: parent.top
              height: 1
              color: Theme.alpha(Theme.fg, Style.cardBorderAlpha)
            }

            Rectangle {
              anchors.fill: parent
              anchors.leftMargin: 34
              anchors.rightMargin: 8
              anchors.topMargin: 8
              anchors.bottomMargin: 8
              radius: Style.radiusSmall - 2
              color: Theme.alpha(Theme.bg, 0.5)
              border.width: 1
              border.color: pwInput.activeFocus
                ? Theme.alpha(Theme.accent, 0.5)
                : Theme.alpha(Theme.fg, Style.surfaceBorderAlpha)

              TextInput {
                id: pwInput
                anchors.left: parent.left
                anchors.right: goBtn.left
                anchors.leftMargin: 9
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                color: Theme.fg
                font.family: Style.fontFamily
                font.pixelSize: Style.fontLabel
                clip: true
                focus: parent.visible
                onTextChanged: panel.passwordDraft = text
                onVisibleChanged: {
                  if (!visible)
                    return
                  text = panel.passwordDraft
                  forceActiveFocus()
                }
                Component.onCompleted: {
                  text = panel.passwordDraft
                  if (visible)
                    forceActiveFocus()
                }
                onAccepted: panel.submitPassword(netRow.modelData)

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: pwInput.text.length === 0
                  text: "Password"
                  color: Theme.fgDim
                  font: pwInput.font
                }
              }

              Icon {
                id: goBtn
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                size: Style.iconSmall
                name: "check"
                color: pwInput.text.length > 0 ? Theme.accent : Theme.fgDim

                StateLayer {
                  anchors.margins: -4
                  radius: 6
                  onClicked: panel.submitPassword(netRow.modelData)
                }
              }
            }
          }
        }
      }
    }
  }
}
