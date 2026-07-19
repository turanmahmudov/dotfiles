pragma Singleton
import QtQuick
import Quickshell

QtObject {
  function cycleNext() {
    Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"])
  }
}
