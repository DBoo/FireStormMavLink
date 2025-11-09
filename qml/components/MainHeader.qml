pragma ComponentBehavior: Bound

import QtQuick
import QtCore
import QtQuick.Controls
import QtQuick.Dialogs
import QtLocation
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtPositioning
import "qrc:/qml/components" as FS
import Controller 1.0

Pane {
    id: root

    required property bool useDark
    property color startColor : useDark ? Qt.darker(controller.connectionColor):Qt.lighter(controller.connectionColor)
    property color stopColor : useDark ? "black" : "white"
    signal showPX4Config()
    background: Rectangle {

        gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: root.startColor }
                GradientStop { position: 0.40; color: root.stopColor }
                GradientStop { position: 1.0; color: root.stopColor }
            }
    }
    Image {
        id: logoI
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        sourceSize.height: root.height*.90
        fillMode: Image.PreserveAspectFit
        smooth: true
        source: root.useDark ? "qrc:/icons/light/firestormlogo.svg" : "qrc:/icons/dark/firestormlogo.svg"
    }
    Label {
        id: statusL
        anchors.left: logoI.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignLeft
        font.bold: true
        text: controller.connectionStatus === Controller.NotConnected ? "Disconnected" : "Connected"

    }
    PX4Config {
        id: px4Config
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        onClicked: {
            console.debug("PX4 clicked")
            root.showPX4Config();
        }
    }
}
