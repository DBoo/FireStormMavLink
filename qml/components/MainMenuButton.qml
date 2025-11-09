import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

Rectangle {
    id: root
    implicitHeight: 42
    implicitWidth: 42
    radius: 6
    border.width: 1
    border.color: useDarkTheme ? Qt.lighter(Material.background,.75) : Qt.darker(Material.background,.75)
    color: useDarkTheme ? Qt.lighter(Material.background,.25) : Qt.darker(Material.background,.25)
    property bool useDarkTheme: Material.theme === Material.Dark
    signal pressed();
    Component.onCompleted: {
        root.color.a = 0.5
    }
    Label {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "\u2630" //unicode for hamburger menu
        font.bold: true
        font.pixelSize: 28

    }
    MouseArea {
        id: ma
        anchors.fill: parent
        onClicked: {
            root.pressed()
        }
    }
}
