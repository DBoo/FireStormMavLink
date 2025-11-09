pragma ComponentBehavior: Bound

import QtQuick
import QtCore
import QtQuick.Controls
import QtQuick.Dialogs
import QtLocation
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtPositioning
import Qt.labs.animation

import "qrc:/qml/components" as FS

ApplicationWindow {
    id: root
    objectName: "mainwindow"
    width: Screen.width
    height: Screen.height
    title: Qt.application.name
    visible: true
    Material.theme: Material.Dark
    property bool useDarkTheme : Material.theme === Material.Dark
    Material.accent: Material.theme === Material.Dark ?  Material.Red : Material.color(Material.Blue,Material.Shade700);
    Material.primary: Material.theme === Material.Dark ? Material.Indigo : Material.Cyan
    Material.background : Material.theme === Material.Dark ? "#116116116" : "#eedeedeed"
    Component.onCompleted: {
        batteryImageProvider.setUseDarkTheme(useDarkTheme);
    }
    onUseDarkThemeChanged: {
        console.debug("SET USE DART THEME TO " < useDarkTheme)
        batteryImageProvider.setUseDarkTheme(useDarkTheme);

    }

    Plugin {
        id: mapPlugin
        name: "osm"
        PluginParameter { name: "osm.mapping.highdpi_tiles"; value: true }
    }

    Settings {
        id: settings
        // Save and restore window size for desktop
        property alias x: root.x
        property alias y: root.y
        property alias width: root.width
        property alias height: root.height
    }
    StateGroup {
        id: viewState
        property string previous_state: ""
        states: [
            State {
                name: "show_px4_config"
                PropertyChanges {
                    target: px4IPDialog
                    opacity: 1.0
                    focus: true
                }
                PropertyChanges {
                    target: map
                    enabled: false
                }
                PropertyChanges {
                    target: mapOverlay; visible: true

                }
            },
            State {
                name: "select_area";
                PropertyChanges {target: drag; enabled: false}
                PropertyChanges {target: ma; enabled: false}
                PropertyChanges {target: ma_for_select_area; enabled: true}
                PropertyChanges {target: selectArea; visible: true}
            }
        ]
    }
    header: FS.MainHeader {
        anchors.left: parent.left
        anchors.right: parent.right
        height:40
        useDark: root.useDarkTheme
        onShowPX4Config: {
            viewState.state = "show_px4_config"
        }
    }
    Rectangle {
        id: mapOverlay
        anchors.fill: parent
        visible: false
        color: "black"
        opacity: 0.5
        z: 2
    }
    Map {
        id: map
        property bool centerOnOwnship: false;
        property bool pinchAdjustingZoom: false

        anchors.fill: parent
        plugin: mapPlugin
        // visibleRegion: controller.areaOfInterest
        zoomLevel: 4
        color: Material.background
        property real myBearing: 0
        minimumZoomLevel: 2
        maximumZoomLevel: 30
        center {
            // Schantz Ave Dayton
            latitude: 39.72648267419729
            longitude: -84.16954198985559
        }

        onMyBearingChanged: {
            map.setBearing(myBearing,map.center)
        }
        function resetPinchMinMax() {
            pinch.persistentScale = 1
            pinch.scaleAxis.minimum = Math.pow(2, root.minimumZoomLevel - map.zoomLevel + 1)
            pinch.scaleAxis.maximum = Math.pow(2, root.maximumZoomLevel - map.zoomLevel - 1)
        }
        MapRectangle {
            id: selectArea
            /* Currently not used */
            border.width: 3
            border.color: "red"
            visible: false
            color: "#555"
            opacity: .4
            property bool areaValid : (topLeft.latitude > bottomRight.latitude) && (topLeft.longitude < bottomRight.longitude)
        }
        FS.FlightActionToolBar {
            id: flightToolBar
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.top: parent.top
            anchors.topMargin: 200
            anchors.verticalCenterOffset: -50
            z: 5
        }

        FS.MapToolButton {
            id: centerMap
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin:50
            anchors.rightMargin:25
            iconName : root.useDarkTheme ? "qrc:/icons/light/center.svg" :"qrc:/icons/dark/center.svg"
            onClicked: {
                map.center = myPosition.coordinate
            }
        }
        MapQuickItem {
            id: myPosition
            visible: true
            sourceItem: Image {
                id: name
                source:  root.useDarkTheme ?   "qrc:/icons/light/airplane.svg" : "qrc:/icons/dark/airplane.svg"
                width: 42
                height: 42
            }
            anchorPoint: Qt.point(sourceItem.width/2, sourceItem.height/2)
            coordinate {
                latitude: controller.vehiclePostion.latitude
                longitude: controller.vehiclePostion.longitude
            }
            onCoordinateChanged:  {
                map.center = coordinate
            }
            z:4
        }
        BoundaryRule on zoomLevel {
            id: br
            minimum: map.minimumZoomLevel
            maximum: map.maximumZoomLevel
        }
        PinchHandler {
            id: pinch
            // Used on devices with a touch screen
            target: null
            property real rawBearing: 0
            property geoCoordinate startCentroid
            onActiveChanged: if (active) {
                flickAnimation.stop()
                pinch.startCentroid = map.toCoordinate(pinch.centroid.position, false)
            } else {
                flickAnimation.restart(centroid.velocity)
                map.resetPinchMinMax()
            }
            onScaleChanged: (delta) => {
                map.pinchAdjustingZoom = true
                map.zoomLevel += Math.log2(delta)
                map.alignCoordinateToPoint(pinch.startCentroid, pinch.centroid.position)
                map.pinchAdjustingZoom = false
            }
            onRotationChanged: (delta) => {
                if (!root.lockRotation) {
                    pinch.rawBearing -= delta
                    // snap to 0° if we're close enough
                    map.bearing = (Math.abs(pinch.rawBearing) < 5) ? 0 : pinch.rawBearing
                    map.alignCoordinateToPoint(pinch.startCentroid, pinch.centroid.position)
                }
            }
            grabPermissions: PointerHandler.TakeOverForbidden
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onWheel: (mouse) => {
                if (mouse.angleDelta.y < 0)
                    map.zoomLevel -= 0.5
                else
                    map.zoomLevel += 0.5
            }
        }
        DragHandler {
            id: drag
            signal flickStarted // for autotests only
            signal flickEnded
            target: null

            onTranslationChanged: (delta) => map.pan(-delta.x, -delta.y)
            onActiveChanged: if (active) {
                flickAnimation.stop()
            } else {
                flickAnimation.restart(centroid.velocity)
            }
        }

        property vector3d animDest
        onAnimDestChanged: if (flickAnimation.running) {
            const delta = Qt.vector2d(animDest.x - flickAnimation.animDestLast.x, animDest.y - flickAnimation.animDestLast.y)
            map.pan(-delta.x, -delta.y)
            flickAnimation.animDestLast = animDest
        }
        onScaleChanged: {
            console.debug("SCALE CHANGED , RECOMPUTE NUM OF LINES OF LONGITUDE..")
        }
        Vector3dAnimation on animDest {
            id: flickAnimation
            property vector3d animDestLast
            from: Qt.vector3d(0, 0, 0)
            duration: 500
            easing.type: Easing.OutQuad
            onStarted: drag.flickStarted()
            onStopped: drag.flickEnded()

            function restart(vel) {
                stop()
                map.animDest = Qt.vector3d(0, 0, 0)
                animDestLast = Qt.vector3d(0, 0, 0)
                to = Qt.vector3d(vel.x / duration * 100, vel.y / duration * 100, 0)
                start()
            }
        }

        Rectangle {
            id: mainToolbar
            implicitHeight: 60
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            color: "transparent"
            //Material.foreground: "white"
            //Material.elevation: 2
            RowLayout {
                anchors.fill: parent
                spacing:10
                Item {
                    id: leftSpacer
                    Layout.minimumWidth:4
                }
                FS.BatteryStatus {
                    id: batteryStatus
                    Layout.minimumWidth: 100

                }
                Item {
                    id: midleSpacer
                    Layout.fillWidth: true
                }
                FS.VehicleStatus {
                    id: vehicleStatus

                }
                Item {
                    id: rightSpacer
                    Layout.minimumWidth:4
                }
            }
        }
        FS.MainMenuButton {
            id: mainMenuButton
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            onPressed: {
                console.log("MAIN BUTTON PRESSED")
            }
        }
    }
    FS.ServerDialog {
        id: px4IPDialog
        useDarkTheme : root.useDarkTheme
        anchors.centerIn: parent
        visible: opacity > 0
        opacity: 0.0
        Behavior on opacity {
            NumberAnimation {duration: 500}
        }
        onCancel: {
            viewState.state = ""
        }
    }
}
