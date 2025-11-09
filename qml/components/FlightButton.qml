import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import com.firestorm.dimensions 1.0

ToolButton {
    id: root
    property bool useDarkTheme: Material.theme === Material.Dark
    required property string iconSource
    implicitHeight : Dimensions.flightActionButton.height
    implicitWidth: Dimensions.flightActionButton.width
    flat: true

    background: Rectangle {
        color: root.pressed ? Material.color(Material.LightBlue) : "transparent"
        anchors.fill: parent
        opacity: root.pressed?  0.5 : 1.0
        Image {
            id: name
            source: root.iconSource
            sourceSize.width: Dimensions.flightActionButton.iconSize
            sourceSize.height: Dimensions.flightActionButton.iconSize

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -10
        }
    }

    contentItem: Label {
        anchors.horizontalCenter: root.horizontalCenter
        anchors.bottom: root.bottom
        // anchors.bottomMargin:Dimensions.flightActionButton.labelMargin
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignBottom
        text: root.text
        color: "white"
    }
}
