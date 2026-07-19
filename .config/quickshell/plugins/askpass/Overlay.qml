import QtQuick
import Quickshell.Io
import qs.Ui

PasswordDialog {
  id: dialog

  property string replyPath: ""
  property string response: ""

  active: replyPath.length > 0
  layerNamespace: "quickshell-askpass"

  function sendReply(text) {
    if (dialog.replyPath.length === 0)
      return
    dialog.response = text
    writer.exec(["timeout", "5", "sh", "-c", '[ -p "$1" ] && exec cat > "$1"', "sh", dialog.replyPath])
    dialog.replyPath = ""
  }

  onSubmitted: (response) => dialog.sendReply(response + "\n")
  onCancelled: dialog.sendReply("")

  Process {
    id: writer
    stdinEnabled: true
    onStarted: {
      writer.write(dialog.response)
      dialog.response = ""
      writer.stdinEnabled = false
    }
    onExited: writer.stdinEnabled = true
  }

  IpcHandler {
    target: "askpass"
    function request(prompt: string, replyPath: string): string {
      if (dialog.replyPath.length > 0)
        return "busy"
      dialog.message = prompt
      dialog.replyPath = replyPath
      return "ok"
    }
    function cancel(replyPath: string): string {
      if (replyPath !== dialog.replyPath)
        return "unknown"
      dialog.replyPath = ""
      return "ok"
    }
  }
}
