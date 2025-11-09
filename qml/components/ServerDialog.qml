import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import com.firestorm.dimensions 1.0
import Controller 1.0

Rectangle {
    id: root
    height: Dimensions.serverDialog.height
    width: Dimensions.serverDialog.width
    radius: Dimensions.serverDialog.radius
    required property bool useDarkTheme
    color: useDarkTheme ? Qt.lighter(Material.background) : Qt.darker(Material.background)

    border.width: Dimensions.serverDialog.borderWidth
    border.color : useDarkTheme ?  Qt.darker(Material.foreground) : Qt.lighter(Material.foreground)
    property var connectionStatus : controller.connectionStatus
    signal accept(string ip)
    signal cancel()
    onConnectionStatusChanged: {
        if (root.state === "connecting_to_server" && connectionStatus === Controller.Connected) {
            root.state = ""
            root.cancel()
        }
    }

    states: [
        State {
            name: "connecting_to_server"
            PropertyChanges {
                target: connectingIndicator; running: true
            }
            PropertyChanges {
                target: messageL; visible: true; text: "Connecting ....."
            }
            PropertyChanges {
                target: acceptB; enabled: false
            }
            StateChangeScript {
                script: {
                    connectingTimer.start();
                }
            }
        },
        State {
            name: "connected_to_server"
            PropertyChanges {
                target: connectingIndicator; running: false
            }
            PropertyChanges {
                target: messageL; visible: true; text: "Connected to Ground Station"; color: "green"
            }
            PropertyChanges {
                target: acceptB; enabled: false
            }

            //when: controller.groundStationConnected && (ipAddressF.text === controller.groundStationIP)
        },
        State {
            name: "editing_name"
            PropertyChanges {
                target: connectingIndicator; running: false
            }

            PropertyChanges {
                target: acceptB; enabled: true
            }
            when: (ipAddressF.text !== controller.px4IPAddress) &&
                  !ipAddressF.acceptableInput
        }

    ]
    onStateChanged: {
        console.debug("STATE SET TO " , state)
    }

    Timer {
        id: connectingTimer
        interval:3500
        repeat: false
        onTriggered: {
            if( root.state === "connecting_to_server")
                root.state = ""
        }
    }

    Image {
        id: icon
        anchors.verticalCenter: title.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: Dimensions.serverDialog.horizontalMargin
        sourceSize.height: Dimensions.settingsButton.iconSize
        sourceSize.width: Dimensions.settingsButton.iconSize
        source: !root.useDarkTheme ? "qrc:/icons/light/px4logo.png" :"qrc:/icons/dark/px4logo.png"
    }

    Label {
        id: title
        anchors.top: parent.top
        anchors.topMargin : Dimensions.serverDialog.verticalMargin
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: 22
        text: "PX4 IP Settings"


    }
    TextField {
        id: ipAddressF
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: title.bottom
        anchors.topMargin: Dimensions.serverDialog.verticalMargin
        maximumLength: 15
        width: Dimensions.serverDialog.ipaddressFieldWidth
        placeholderText: "IP Address"
        placeholderTextColor: Material.foreground
        validator: RegularExpressionValidator{
            id: regValidator
            regularExpression:/[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}/
        }
        color:  acceptableInput ? Material.foreground : "red"
        font.pixelSize: 20
        inputMethodHints:Qt.ImhFormattedNumbersOnly
    }
    TextField {
        id: portF
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: ipAddressF.bottom
        anchors.topMargin: Dimensions.serverDialog.verticalMargin
        maximumLength: 5
        width: Dimensions.serverDialog.ipaddressFieldWidth
        placeholderText: "Port Number"
        placeholderTextColor: Material.foreground
        validator: IntValidator{
            id: portValidator
            bottom: 10
            top: 50000
        }
        color:  acceptableInput ? Material.foreground : "red"
        font.pixelSize: 20
        inputMethodHints:Qt.ImhDigitsOnly
    }
    BusyIndicator {
        id: connectingIndicator
        anchors.verticalCenter: messageL.verticalCenter
        anchors.right: messageL.left
        anchors.rightMargin:  Dimensions.serverDialog.horizontalMargin
        width: 48
        height: 48
        running: false
    }
    Text {
        id: messageL
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: portF.bottom
        anchors.topMargin: Dimensions.serverDialog.verticalMargin
        color: Material.foreground
    }


    DialogActionButton {
        id: acceptB
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        anchors.right: parent.right
        anchors.rightMargin: 22
        icon_src: root.useDarkTheme ? "qrc:/icons/light/check.svg" : "qrc:/icons/dark/check.svg"
        text: "Accept"
        opacity: enabled ? 1.0 : 0.4
        enabled: ipAddressF.acceptableInput && portF.acceptableInput
        onClicked: {
            root.state = "connecting_to_server"
            controller.connectToPX4(ipAddressF.text,parseInt(portF.text))
        }
    }
    DialogActionButton {
        id: cancelB
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        anchors.right: acceptB.left
        anchors.rightMargin: 22
        icon_src: root.useDarkTheme ? "qrc:/icons/light/cancel.svg" : "qrc:/icons/dark/cancel.svg"
        text: "Cancel"
        opacity: enabled ? 1.0 : 0.4
        onClicked: {
            // root.state = ""
            root.cancel()
        }
    }
    Component.onCompleted: {
        ipAddressF.text = controller.px4IPAddress
        portF.text = controller.px4Port

    }
}
