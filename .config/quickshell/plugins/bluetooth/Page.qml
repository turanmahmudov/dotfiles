import QtQuick
import qs.Commons
import qs.Ui

PanelPage {
  id: panel
  title: "Bluetooth"
  hasSwitch: true
  switchOn: Bt.powered
  onSwitchToggled: Bt.togglePower()

  property string openAddress: ""

  Item {
    width: parent.width
    height: btHeader.implicitHeight

    SectionHeader {
      id: btHeader
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      topPadding: 0
      bottomPadding: 0
      text: "Devices"
    }

    Icon {
      id: btScanIcon
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      size: Style.iconSmall
      name: "refresh-cw"
      transformOrigin: Item.Center
      color: (btScan.containsMouse || Bt.scanning) ? Theme.accent : Theme.fgDim

      RotationAnimator on rotation {
        running: Bt.scanning
        loops: Animation.Infinite
        from: 0
        to: 360
        duration: 900
        onRunningChanged: if (!running) btScanIcon.rotation = 0
      }

      StateLayer {
        id: btScan
        anchors.margins: -6
        radius: Style.radiusSmall
        onClicked: Bt.scan()
      }
    }
  }

  Placeholder {
    visible: devList.count === 0
    busy: Bt.scanning
    text: {
      if (!Bt.powered)
        return "Bluetooth is off"
      return Bt.scanning ? "Looking for devices…" : "No devices found"
    }
  }

  Column {
    width: parent.width
    spacing: Style.spaceTight

    Repeater {
      id: devList
      model: Bt.devices

      delegate: Column {
        id: devItem
        required property var modelData
        readonly property bool open: panel.openAddress === modelData.address && modelData.paired

        width: parent.width
        spacing: Style.spaceTight

        ListRow {
          id: devRow
          readonly property var modelData: devItem.modelData

          readonly property bool hasBattery: modelData.connected && modelData.batteryAvailable
          readonly property int batteryPercent: Math.round(modelData.battery <= 1
            ? modelData.battery * 100 : modelData.battery)
          readonly property bool lowBattery: hasBattery && batteryPercent <= 20
          readonly property string action: Bt.actions[modelData.address] || ""
          readonly property string failure: Bt.failures[modelData.address] || ""

          iconName: modelData.connected ? "bluetooth-connected" : "bluetooth"
          label: modelData.name || modelData.address
          sublabel: devRow.failure
          active: modelData.connected
          value: {
            if (devRow.action === "connect")
              return "Connecting…"
            if (devRow.action === "disconnect")
              return "Disconnecting…"
            if (devRow.failure.length > 0)
              return "Failed"
            if (devRow.hasBattery)
              return devRow.batteryPercent + "%"
            if (devRow.modelData.connected)
              return "Connected"
            if (devRow.modelData.pairing)
              return "Pairing…"
            return devRow.modelData.paired ? "" : "New"
          }
          valueColor: (devRow.lowBattery || devRow.failure.length > 0) ? Theme.urgent : (devRow.active ? Theme.accent : Theme.fgDim)
          valueIconName: devRow.hasBattery ? Icons.battery(devRow.batteryPercent, false) : ""
          valueIconColor: devRow.lowBattery ? Theme.urgent : Theme.accent
          onClicked: {
            if (devRow.modelData.connected)
              panel.openAddress = devItem.open ? "" : devRow.modelData.address
            else
              Bt.activate(devRow.modelData)
          }
          hasDetail: devRow.modelData.paired
          detailOpen: devItem.open
          onDetailRequested: panel.openAddress = devItem.open ? "" : devRow.modelData.address

          DetailRow {
            visible: devItem.modelData.connected
            inset: 34
            label: "Disconnect"
            onClicked: {
              panel.openAddress = ""
              Bt.activate(devItem.modelData)
            }
          }

          DetailRow {
            inset: 34
            label: "Trusted"
            hasSwitch: true
            checked: devItem.modelData.trusted
            onClicked: Bt.toggleTrusted(devItem.modelData)
          }

          DetailRow {
            inset: 34
            label: "Forget device"
            confirmLabel: "Click again to forget"
            danger: true
            onClicked: {
              panel.openAddress = ""
              Bt.forget(devItem.modelData)
            }
          }
        }
      }
    }
  }
}
