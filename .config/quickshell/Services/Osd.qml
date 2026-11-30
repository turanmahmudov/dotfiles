pragma Singleton
import QtQuick

QtObject {
  signal levelRequested(string iconName, real level)
  signal messageRequested(string iconName, string message)

  function showLevel(iconName, level) {
    levelRequested(iconName, level)
  }

  function showMessage(iconName, message) {
    messageRequested(iconName, message)
  }
}
