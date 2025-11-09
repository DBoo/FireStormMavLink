import QtQuick
import QtCore
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
Rectangle {
    id: root
    implicitHeight: 40
    implicitWidth: px4_icon.width*1.1
    radius: 6
    border.width: 1
    border.color: useDarkTheme ? Qt.lighter(Material.background,.75) : Qt.darker(Material.background,.75)
    color: useDarkTheme ? Qt.lighter(Material.background,.50) : Qt.darker(Material.background,.50)
    property bool useDarkTheme: Material.theme === Material.Dark
    signal clicked()
    Component.onCompleted: {
        root.color.a = 0.5
    }
    Image {
        id: px4_icon
        source: !useDarkTheme ? "qrc:/icons/light/px4logo.png" :"qrc:/icons/dark/px4logo.png"
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        sourceSize.height: root.height*.90
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        onClicked: {
            root.clicked()
        }
    }
}
