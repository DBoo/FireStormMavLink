pragma Singleton
import QtQuick 2.0
/**
 *  \brief Singleton to have dimensions abstracted
 *
 *  We have a dimension file for each platform.  The platform is set in the CMakefileList.txt
 *  so only compile in dimension file for a particular platform
 */
QtObject {
    property int tabButtonRadius:16
    property int mapButtonHeight: 84
    property int mapButtonWidth:84
    property int mapButtonRadius:14
    property int mapButtonIconSize:68
    property int centerMapRightOffset:50
    property int centerMapBottomOffset:20
    property int compassMapRightOffset: 50
    property int compassMapTopOffset: 50
    property int zoomButtonAreaHeight: 120
    property int zoomButtonAreaWidth: 54
    property int zoomButtonHeight:58
    property int zoomButtonWidth:54
    property int zoomButtonRadius:12
    property int zoomButtonsLeftOffset: 50
    property int zoomButtonsBottomOffset: 20
    property QtObject flightActionButton: QtObject {
        property int height:64
        property int width: 64
        property int iconSize: 48
        property int labelMargin:5
    }

    property QtObject dialogActionButton: QtObject {
        property int height:40
        property int width: 160
        property int radius: 6
        property int iconSize: 28
        property int iconSpacing:12
    }
    property QtObject statusArea: QtObject {
        id: status_area
        property int height: 36
        property int iconSize:26
        property int iconRightMargin:32
        property int fontSize:20

    }

    property QtObject serverDialog: QtObject {
        id: server_dialog
        property int height: 400
        property int width: 600
        property int radius: 12
        property int verticalMargin: 32
        property int horizontalMargin: 24
        property int borderWidth: 2
        property int ipaddressFieldWidth: 240
        property int iconSize: 32

    }
    property QtObject settingsButton: QtObject {
        id: settings_button
        property int height: 64
        property int width: 220
        property int radius: 18
        property int iconSize:38
        property int iconSpacing:22
    }
    property QtObject toolbarButton : QtObject {
        property  int width:50
        property  int height:46
        property int iconSize: 40
        property int iconSpacing: 10
    }
}

