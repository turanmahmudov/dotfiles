import QtQuick
import Quickshell.Services.Polkit
import qs.Ui

PasswordDialog {
  id: dialog

  readonly property var flow: agent.flow

  active: agent.isActive && flow !== null
  layerNamespace: "quickshell-polkit"
  message: flow ? flow.message : ""
  placeholder: (flow && flow.inputPrompt) ? flow.inputPrompt : "Password"
  failed: !!(flow && flow.failed)
  responseVisible: !!(flow && flow.responseVisible)
  inputEnabled: !!(flow && flow.isResponseRequired)
  supplementaryText: {
    if (flow && flow.supplementaryMessage)
      return flow.supplementaryMessage
    if (flow && flow.failed)
      return "Authentication failed. Try again."
    return ""
  }
  supplementaryIsError: !!(flow && (flow.supplementaryIsError || flow.failed))

  onSubmitted: (response) => {
    if (dialog.flow && dialog.flow.isResponseRequired)
      dialog.flow.submit(response)
  }
  onCancelled: {
    if (dialog.flow)
      dialog.flow.cancelAuthenticationRequest()
  }

  PolkitAgent {
    id: agent
  }

  Connections {
    target: dialog.flow
    ignoreUnknownSignals: true
    function onFailedChanged() {
      if (dialog.flow && dialog.flow.failed) {
        dialog.clear()
        dialog.startShake()
      }
    }
    function onIsResponseRequiredChanged() {
      dialog.clear()
    }
  }
}
