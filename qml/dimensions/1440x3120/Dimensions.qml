pragma Singleton
import QtQuick 2.0

QtObject {
    property int tabButtonRadius:16
    property int mapButtonHeight: 60
    property int mapButtonWidth:60
    property int mapButtonRadius:10
    property int mapButtonIconSize:54
    property int centerMapLeftOffset:15
    property int centerMapBottomOffset:20
    property int compassMapRightOffset: 30
    property int compassMapTopOffset: 10
    property int zoomButtonAreaHeight: 120
    property int zoomButtonAreaWidth: 54
    property int zoomButtonHeight:58
    property int zoomButtonWidth:54
    property int zoomButtonRadius:12
    property int zoomButtonsLeftOffset: 50
    property int zoomButtonsBottomOffset: 20

    property QtObject dialogActionButton: QtObject {
        property int height:40
        property int width: 160
        property int radius: 6
        property int iconSize: 28
        property int iconSpacing:12
    }
    property QtObject statusArea: QtObject {
        id: status_area
        property int height: 32
        property int iconSize:26
        property int iconLeftMargin:16
        property int fontSize:18

    }
    property QtObject settingsDialog: QtObject {
        id: settings_dialog
        property int height: 280
        property int width: 480
        property int tabButtonHeight: 32
        property int tabButtonWidth:140
        property int tabButtonRadius:12
        property int tabButtonIconSpacing:10
        property int tabButtonIconSize:28
        property int tabButtonChevronSize:24

        property int horizontalMargin:24
        property int verticalMarrgin:18
        property int rowSpacing: 20
        property int columnSpacing: 26
    }

    property QtObject droneDialog: QtObject {
        id: drone_dialog
        property int height: 320
        property int width: 400
        property int radius: 10
        property int borderWidth: 1
        property int topMargin: 10
        property int selectorButtonSize: 62
        property int selectorIcnSize: 42
        property int  selectButtonRadius: 6
    }

    property QtObject markerDialog: QtObject {
        id: marker_dialog
        property int height: 320
        property int width: 320
        property int radius: 8
        property int borderWidth: 1
        property int selectorButtonSize: 62
        property int selectorIcnSize: 42
        property int  selectButtonRadius: 6

    }
    property QtObject serverDialog: QtObject {
        id: server_dialog
        property int height: 280
        property int width: 400
        property int radius: 8
        property int verticalMargin: 28
        property int horizontalMargin: 20
        property int borderWidth: 1
        property int ipaddressFieldWidth: 220
        property int iconSize: 28

    }
    property QtObject settingsButton: QtObject {
        id: settings_button
        property int height: 48
        property int width: 180
        property int radius: 14
        property int iconSize:32
        property int iconSpacing:18

    }
    property QtObject toolbarButton : QtObject {
        property  int width:40
        property  int height:40
        property int iconSize: 36
        property int iconSpacing: 8

    }

    property QtObject slideoutToolBar : QtObject {
        property int height: 42
        property int width: 220
        property int spacing: 10
    }
    property QtObject infoArea: QtObject {
        id: info_area
        property int openButtonWidth: 40
        property int openButtonRadius: 6
    }
}

