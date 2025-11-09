import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import Controller 1.0

Pane {
    id: root
    property bool useDarkTheme: Material.theme === Material.Dark
    background: Rectangle {
        anchors.fill: parent
        radius: 6
        border.width: 1
        border.color: useDarkTheme ? Qt.lighter(Material.background,.75) : Qt.darker(Material.background,.75)
        color: useDarkTheme ? Qt.lighter(Material.background,.25) : Qt.darker(Material.background,.25)
        opacity: 0.7
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 4
        FlightButton {
            id: takeoffB
            text: "Takeoff"
            iconSource: "qrc:/icons/light/takeoff.svg"
            onClicked: {
                controller.takeOff()
            }
        }
        FlightButton {
            id: landB
            text: "Land"
            iconSource: "qrc:/icons/light/land.svg"
            onClicked: {
                controller.land();
            }
        }
    }
}
