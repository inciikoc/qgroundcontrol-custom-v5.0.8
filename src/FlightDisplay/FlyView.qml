/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import QtLocation
import QtPositioning
import QtQuick.Window
import QtQml.Models

import QGroundControl
import QGroundControl.Controllers
import QGroundControl.Controls
import QGroundControl.FactSystem
import QGroundControl.FlightDisplay
import QGroundControl.FlightMap
import QGroundControl.Palette
import QGroundControl.ScreenTools
import QGroundControl.Vehicle

// 3D Viewer
import Viewer3D

Item {
    id: _root

    // ============================================================
    // ROOT PROPERTIES
    // ============================================================

    property var planController:   _planController
    property var guidedController: _guidedController

    property bool utmspSendActTrigger: false

    PlanMasterController {
        id:                    _planController
        flyView:               true
        Component.onCompleted: start()
    }

    property bool _isFullWindowItemDark:
        mapControl ? mapControl.isSatelliteMap : false

    property var _activeVehicle:
        QGroundControl.multiVehicleManager.activeVehicle

    property var _missionController:
        _planController.missionController

    property var _geoFenceController:
        _planController.geoFenceController

    property var _rallyPointController:
        _planController.rallyPointController

    property real _margins:
        ScreenTools.defaultFontPixelWidth / 2

    property var _guidedController:
        guidedActionsController

    property var _guidedValueSlider:
        guidedValueSlider

    property var _widgetLayer:
        widgetLayer

    property real _toolsMargin:
        ScreenTools.defaultFontPixelWidth * 0.75

    property rect _centerViewport:
        Qt.rect(0, 0, width, height)

    property real _rightPanelWidth:
        ScreenTools.defaultFontPixelWidth * 30

    property var _mapControl:
        mapControl

    property real _fullItemZorder: 0

    property real _pipItemZorder:
        QGroundControl.zOrderWidgets

    function dropMainStatusIndicatorTool() {
        toolbar.dropMainStatusIndicatorTool()
    }

    // ============================================================
    // TOOL INSETS
    // ============================================================

    QGCToolInsets {
        id: _toolInsets

        leftEdgeBottomInset: 0
        bottomEdgeLeftInset: 0
    }

    // ============================================================
    // TOOLBAR
    // ============================================================

    FlyViewToolBar {
        id: toolbar

        visible:
            !QGroundControl.videoManager.fullScreen
    }

    // ============================================================
    // ANA EKRAN
    // ============================================================

    Item {
        id: mapHolder

        anchors.top:    toolbar.bottom
        anchors.bottom: parent.bottom
        anchors.left:   parent.left
        anchors.right:  parent.right

        // Sol = %45
        // Sağ = %55
        property real leftRatio: 0.45

        // Üst = %58
        // Alt = %42
        property real topRatio: 0.58

        // ========================================================
        // SOL ÜST - HARİTA
        // ========================================================

        Item {
            id: mapPanel

            anchors.left: parent.left
            anchors.top:  parent.top

            width:
                parent.width * mapHolder.leftRatio

            height:
                parent.height * mapHolder.topRatio

            clip: true

            visible:
                !viewer3DWindow.isOpen

            FlyViewMap {
                id: mapControl

                planMasterController:
                    _planController

                rightPanelWidth:
                    ScreenTools.defaultFontPixelHeight * 9

                pipView:
                    mapPipController

                pipMode:
                    false

                toolInsets:
                    customOverlay.totalToolInsets

                mapName:
                    "FlightDisplayView"

                enabled:
                    !viewer3DWindow.isOpen
            }

            // FlyViewMap'in PipState yapısını bozmuyoruz.
            // Ancak PiP ekranda gösterilmiyor.
            PipView {
                id: mapPipController

                anchors.fill:
                    parent

                item1IsFullSettingsKey:
                    "CustomLeftMapPanel"

                item1:
                    mapControl

                item2:
                    null

                show:
                    false

                property real leftEdgeBottomInset: 0
                property real bottomEdgeLeftInset: 0
            }
        }

        // ========================================================
        // SAĞ ÜST - VIDEO
        // ========================================================

        Rectangle {
            id: videoPanel

            anchors.left:
                mapPanel.right

            anchors.right:
                parent.right

            anchors.top:
                parent.top

            height:
                parent.height * mapHolder.topRatio

            color:
                "black"

            clip:
                true

            visible:
                !viewer3DWindow.isOpen

            z:
                1

            FlyViewVideo {
                id: videoControl

                pipView:
                    videoPipController

                visible:
                    true
            }

            PipView {
                id: videoPipController

                anchors.fill:
                    parent

                item1IsFullSettingsKey:
                    "CustomRightVideoPanel"

                item1:
                    videoControl

                item2:
                    null

                show:
                    false

                property real leftEdgeBottomInset: 0
                property real bottomEdgeLeftInset: 0
            }

            // Video akışı yokken ekrana yazı
            QGCLabel {
                anchors.centerIn:
                    parent

                visible:
                    !QGroundControl.videoManager.hasVideo

                text:
                    "VIDEO BEKLENİYOR"

                color:
                    "white"

                font.pointSize:
                    14

                z:
                    1
            }
        }

        // ========================================================
        // VIDEO HUD
        // ========================================================

        Rectangle {
            id: hudPanel

            anchors.fill:
                videoPanel

            visible:
                videoPanel.visible

            z:
                2

            color:
                "transparent"

            border.color:
                "white"

            border.width:
                1

            // ----------------------------------------------------
            // ARMED / DISARMED
            // ----------------------------------------------------

            QGCLabel {
                anchors.horizontalCenter:
                    parent.horizontalCenter

                anchors.top:
                    parent.top

                anchors.topMargin:
                    20

                text:
                    (_activeVehicle && _activeVehicle.armed)
                    ? "ARMED"
                    : "DISARMED"

                color:
                    (_activeVehicle && _activeVehicle.armed)
                    ? "lime"
                    : "red"

                font.pointSize:
                    18
            }

            // ----------------------------------------------------
            // SPEED
            // ----------------------------------------------------

            QGCLabel {
                anchors.left:
                    parent.left

                anchors.top:
                    parent.top

                anchors.leftMargin:
                    20

                anchors.topMargin:
                    20

                text:
                    "SPD\n"
                    +
                    ((_activeVehicle && _activeVehicle.armed)
                     ? _activeVehicle.groundSpeed.rawValue.toFixed(1)
                     : "0.0")

                color:
                    "white"

                font.pointSize:
                    14
            }

            // ----------------------------------------------------
            // ALTITUDE
            // ----------------------------------------------------

            QGCLabel {
                anchors.right:
                    parent.right

                anchors.top:
                    parent.top

                anchors.rightMargin:
                    20

                anchors.topMargin:
                    20

                text:
                    "ALT\n"
                    +
                    ((_activeVehicle && _activeVehicle.armed)
                     ? _activeVehicle.altitudeRelative.rawValue.toFixed(1)
                     : "0.0")

                color:
                    "white"

                font.pointSize:
                    14
            }

            // ----------------------------------------------------
            // CROSSHAIR
            // ----------------------------------------------------

            Item {
                anchors.centerIn:
                    parent

                width:
                    80

                height:
                    80

                Rectangle {
                    anchors.centerIn:
                        parent

                    width:
                        80

                    height:
                        3

                    color:
                        "lime"
                }

                Rectangle {
                    anchors.centerIn:
                        parent

                    width:
                        3

                    height:
                        80

                    color:
                        "lime"
                }
            }

            // ----------------------------------------------------
            // GPS
            // ----------------------------------------------------

            QGCLabel {
                anchors.horizontalCenter:
                    parent.horizontalCenter

                anchors.bottom:
                    parent.bottom

                anchors.bottomMargin:
                    20

                text:
                    "GPS: "
                    +
                    (_activeVehicle
                     ? "CONNECTED"
                     : "NO GPS")

                color:
                    "white"

                font.pointSize:
                    14
            }
        }

        // ========================================================
        // SOL ALT - TELEMETRİ
        // ========================================================

        Rectangle {
            id: telemetryPanel

            anchors.left:
                parent.left

            anchors.right:
                mapPanel.right

            anchors.top:
                mapPanel.bottom

            anchors.bottom:
                parent.bottom

            visible:
                !viewer3DWindow.isOpen

            color:
                "#202020"

            border.color:
                "white"

            border.width:
                1

            GridLayout {
                anchors.fill:
                    parent

                anchors.margins:
                    20

                columns:
                    2

                rowSpacing:
                    12

                columnSpacing:
                    12

                // =================================================
                // GROUND SPEED
                // =================================================

                Rectangle {
                    Layout.fillWidth:
                        true

                    Layout.fillHeight:
                        true

                    color:
                        "#111111"

                    border.color:
                        "#555555"

                    border.width:
                        1

                    radius:
                        8

                    Column {
                        anchors.centerIn:
                            parent

                        spacing:
                            6

                        QGCLabel {
                            text:
                                "GND SPD"

                            color:
                                "#00FF66"

                            font.pointSize:
                                11
                        }

                        QGCLabel {
                            text:
                                (_activeVehicle
                                 ? _activeVehicle.groundSpeed.rawValue.toFixed(2)
                                 : "0.00")
                                +
                                " m/s"

                            color:
                                "white"

                            font.pointSize:
                                16
                        }
                    }
                }

                // =================================================
                // AIR SPEED
                // =================================================

                Rectangle {
                    Layout.fillWidth:
                        true

                    Layout.fillHeight:
                        true

                    color:
                        "#111111"

                    border.color:
                        "#555555"

                    border.width:
                        1

                    radius:
                        8

                    Column {
                        anchors.centerIn:
                            parent

                        spacing:
                            6

                        QGCLabel {
                            text:
                                "AIR SPD"

                            color:
                                "#33AAFF"

                            font.pointSize:
                                11
                        }

                        QGCLabel {
                            text:
                                (_activeVehicle
                                 ? _activeVehicle.airSpeed.rawValue.toFixed(2)
                                 : "0.00")
                                +
                                " m/s"

                            color:
                                "white"

                            font.pointSize:
                                16
                        }
                    }
                }

                // =================================================
                // ALTITUDE
                // =================================================

                Rectangle {
                    Layout.fillWidth:
                        true

                    Layout.fillHeight:
                        true

                    color:
                        "#111111"

                    border.color:
                        "#555555"

                    border.width:
                        1

                    radius:
                        8

                    Column {
                        anchors.centerIn:
                            parent

                        spacing:
                            6

                        QGCLabel {
                            text:
                                "ALTITUDE"

                            color:
                                "#FF9933"

                            font.pointSize:
                                11
                        }

                        QGCLabel {
                            text:
                                (_activeVehicle
                                 ? _activeVehicle.altitudeRelative.rawValue.toFixed(2)
                                 : "0.00")
                                +
                                " m"

                            color:
                                "white"

                            font.pointSize:
                                16
                        }
                    }
                }

                // =================================================
                // BATTERY
                // =================================================

                Rectangle {
                    Layout.fillWidth:
                        true

                    Layout.fillHeight:
                        true

                    color:
                        "#111111"

                    border.color:
                        "#555555"

                    border.width:
                        1

                    radius:
                        8

                    Column {
                        anchors.centerIn:
                            parent

                        spacing:
                            6

                        QGCLabel {
                            text:
                                "BATTERY"

                            color:
                                "#FFD700"

                            font.pointSize:
                                11
                        }

                        QGCLabel {
                            text:
                                (_activeVehicle
                                 && _activeVehicle.batteries.count > 0
                                 ? _activeVehicle.batteries
                                     .get(0)
                                     .voltage
                                     .rawValue
                                     .toFixed(2)
                                 : "0.00")
                                +
                                " V"

                            color:
                                "white"

                            font.pointSize:
                                16
                        }
                    }
                }
            }
        }

        // ========================================================
        // SAĞ ALT - MESAJ PANELİ
        // ========================================================

        Rectangle {
            id: messagePanel

            anchors.left:
                videoPanel.left

            anchors.right:
                parent.right

            anchors.top:
                videoPanel.bottom

            anchors.bottom:
                parent.bottom

            visible:
                !viewer3DWindow.isOpen

            color:
                "#303030"

            border.color:
                "white"

            border.width:
                1

            Column {
                anchors.fill:
                    parent

                anchors.margins:
                    12

                spacing:
                    8

                QGCLabel {
                    text:
                        "MESSAGES"

                    color:
                        "white"

                    font.pointSize:
                        18
                }

                QGCLabel {
                    text:
                        _activeVehicle
                        ? "Vehicle connected"
                        : "System disconnected"

                    color:
                        "white"

                    font.pointSize:
                        13
                }

                QGCLabel {
                    text:
                        _activeVehicle
                        ? "Receiving telemetry..."
                        : "Waiting for vehicle..."

                    color:
                        "white"

                    font.pointSize:
                        13
                }
            }
        }

        // ========================================================
        // QGC WIDGET LAYER
        //
        // Eski özelleştirilmiş görünümümüzde bunlar gizliydi.
        // Ancak component'leri bırakıyoruz çünkü controller ve
        // toolInsets tarafındaki referanslar bunları kullanıyor.
        // ========================================================

        FlyViewWidgetLayer {
            id: widgetLayer

            anchors.top:
                parent.top

            anchors.bottom:
                parent.bottom

            anchors.left:
                parent.left

            anchors.right:
                guidedValueSlider.visible
                ? guidedValueSlider.left
                : parent.right

            z:
                _fullItemZorder + 2

            parentToolInsets:
                _toolInsets

            mapControl:
                _mapControl

            visible:
                false

            utmspActTrigger:
                utmspSendActTrigger

            isViewer3DOpen:
                viewer3DWindow.isOpen
        }

        // ========================================================
        // CUSTOM OVERLAY
        // ========================================================

        FlyViewCustomLayer {
            id: customOverlay

            anchors.fill:
                widgetLayer

            z:
                _fullItemZorder + 2

            parentToolInsets:
                widgetLayer.totalToolInsets

            mapControl:
                _mapControl

            visible:
                false
        }

        // ========================================================
        // INSET VIEWER
        // ========================================================

        FlyViewInsetViewer {
            id: widgetLayerInsetViewer

            anchors.top:
                parent.top

            anchors.bottom:
                parent.bottom

            anchors.left:
                parent.left

            anchors.right:
                guidedValueSlider.visible
                ? guidedValueSlider.left
                : parent.right

            z:
                widgetLayer.z + 1

            insetsToView:
                widgetLayer.totalToolInsets

            visible:
                false
        }

        // ========================================================
        // GUIDED ACTIONS
        // ========================================================

        GuidedActionsController {
            id: guidedActionsController

            missionController:
                _missionController

            guidedValueSlider:
                _guidedValueSlider
        }

        // ========================================================
        // GUIDED VALUE SLIDER
        // ========================================================

        GuidedValueSlider {
            id: guidedValueSlider

            anchors.right:
                parent.right

            anchors.top:
                parent.top

            anchors.bottom:
                parent.bottom

            z:
                QGroundControl.zOrderTopMost

            visible:
                false
        }

        // ========================================================
        // 3D VIEWER - v5.0.8 YAPISINI KORUYORUZ
        // ========================================================

        Viewer3D {
            id: viewer3DWindow

            anchors.fill:
                parent
        }
    }
}
