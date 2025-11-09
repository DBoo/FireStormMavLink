import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import com.firestorm.dimensions 1.0

Button {
    id: root
    property bool useDarkTheme: Material.theme === Material.Dark

    height: Dimensions.dialogActionButton.height
    width: Dimensions.dialogActionButton.width
    property string icon_src
    font {
        pointSize: 16
    }
    contentItem: Item {
        id: ct
        anchors.fill:parent
        Image {
            id: icon
            sourceSize.width: Dimensions.dialogActionButton.iconSize
            sourceSize.height: Dimensions.dialogActionButton.iconSize
            source:root.icon_src
            anchors.right: title.left

            anchors.rightMargin: Dimensions.dialogActionButton.iconSpacing
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            id: title
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: Dimensions.dialogActionButton.iconSpacing
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            font: root.font
            text: root.text
        }
    }

}
