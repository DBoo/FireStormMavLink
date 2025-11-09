import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Effects
import com.firestorm.dimensions 1.0

Button {
    id: root
    implicitHeight: Dimensions.mapButtonHeight
    implicitWidth: Dimensions.mapButtonWidth
    required property string iconName
    property int bearing : 0
    background: Rectangle {
        anchors.fill: parent
        radius:  Dimensions.mapButtonRadius
        border.width: 1
        border.color: root.pressed ? Qt.darker(Material.foreground) : Qt.lighter(Material.foreground)
        gradient: Gradient {
            id: grad
            orientation: Gradient.Vertical
            GradientStop { position: 0.15; color: root.pressed ? Material.color(Material.LightBlue) :  Qt.darker(Material.color(Material.LightBlue)) }
            GradientStop { position: 0.80; color: root.pressed ? Material.color(Material.Blue) :  Qt.darker(Material.color(Material.Blue)) }
        }
        opacity: root.pressed ? 0.5 : .7


    }
    contentItem : Image {
        id:img
        fillMode: Image.PreserveAspectCrop
        anchors.centerIn: parent
        sourceSize.width :Dimensions.mapButtonIconSize
        sourceSize.height :Dimensions.mapButtonIconSize

        source: root.iconName
        rotation: root.bearing
    }
}
