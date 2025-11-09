import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import Controller 1.0

Rectangle {
    id: root
    property bool useDarkTheme: Material.theme === Material.Dark
    implicitHeight: 50
    implicitWidth: 94
    radius: 6
    border.width: 1
    border.color: useDarkTheme ? Qt.lighter(Material.background,.75) : Qt.darker(Material.background,.75)
    color: useDarkTheme ? Qt.lighter(Material.background,.25) : Qt.darker(Material.background,.25)
    Component.onCompleted: {
        root.color.a = 0.5
    }

    Image {
        id: battery_icon
        fillMode: Image.PreserveAspectFit
        smooth: true
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        sourceSize.width: 42
        sourceSize.height: 42
        source: useDarkTheme ? "image://batteryIcons/light:" + controller.batteryStatus.percent :
            "image://batteryIcons/dark:" + controller.batteryStatus.percent
    }
    Label {
        id: battery_value
        anchors.left: battery_icon.right
        anchors.leftMargin: 0
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        font.pointSize: 12
        text: controller.batteryStatus.percent +"%"
    }
}
