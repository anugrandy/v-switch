// SPDX-FileCopyrightText: 2026 anugrandy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: root

    required property var theme
    property var entries: []
    property int count: 0
    property int currentIndex: 0
    property real screenAspect: 1.78

    signal indexRequested(int index)
    signal activateRequested(int index)
    signal stepRequested(int delta)

    readonly property real u: width / theme.canvasW
    readonly property int safeIndex: Math.max(0, Math.min(currentIndex, Math.max(0, count - 1)))
    readonly property var current: entries[safeIndex]
    readonly property var geo: theme.build(Math.max(1, count))
    readonly property real iconFit: count <= 8 ? 1 : (count <= 10 ? 0.88 : Math.max(theme.minIconFit, 8.8 / count))
    readonly property int renderer: theme.curveRenderer ? Shape.CurveRenderer : Shape.GeometryRenderer

    readonly property color targetAccent: {
        if (theme.accentMode === "app")
            return current ? current.accent : theme.defaultAccent;
        if (theme.accentMode === "plasma")
            return theme.defaultAccent;
        return theme.fixedAccent;
    }
    property color accent: theme.defaultAccent
    property bool animReady: false
    property bool rapid: false
    property double lastMove: 0
    onTargetAccentChanged: accent = targetAccent
    Behavior on accent {
        enabled: root.animReady && !root.rapid
        ColorAnimation { duration: root.theme.colorDuration }
    }

    onSafeIndexChanged: {
        var now = Date.now();
        rapid = (now - lastMove) < theme.rapidThresholdMs;
        lastMove = now;
        if (rapid) {
            titleFade.stop();
            pill.opacity = 1;
        } else {
            titleFade.restart();
        }
    }

    property real appear: 0
    Behavior on appear {
        NumberAnimation {
            duration: root.theme.showDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.theme.showCurve
        }
    }

    Component.onCompleted: {
        accent = targetAccent;
        animReady = true;
        appear = 1;
    }

    function withAlpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.appear
        scale: root.theme.showStartScale + (1 - root.theme.showStartScale) * root.appear

        Item {
            id: design
            width: root.theme.canvasW
            height: root.theme.canvasH
            scale: root.u
            transformOrigin: Item.TopLeft

            Shape {
                anchors.fill: parent
                preferredRendererType: root.renderer
                ShapePath {
                    strokeColor: "transparent"
                    fillGradient: RadialGradient {
                        centerX: root.theme.cx
                        centerY: root.theme.cy
                        centerRadius: root.theme.auraRadius
                        focalX: centerX
                        focalY: centerY
                        GradientStop { position: 0; color: root.withAlpha(root.accent, root.theme.auraAlpha) }
                        GradientStop { position: 1; color: root.withAlpha(root.accent, 0) }
                    }
                    PathSvg { path: root.theme.circleAt(root.theme.cx, root.theme.cy, root.theme.auraRadius) }
                }
            }

            Band {
                anchors.fill: parent
                curve: root.theme.curveRenderer
                path: root.theme.outerPath
                tone: root.theme.bodyColor
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: root.renderer
                ShapePath {
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    fillGradient: LinearGradient {
                        x1: root.theme.cx - 220
                        y1: root.theme.topY
                        x2: root.theme.cx + 140
                        y2: root.theme.topY + root.theme.triH
                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.theme.frostAlphas[0] * root.theme.frostStrength) }
                        GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, root.theme.frostAlphas[1] * root.theme.frostStrength) }
                        GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, root.theme.frostAlphas[2] * root.theme.frostStrength) }
                    }
                    PathSvg { path: root.theme.ringPath }
                }
            }

            Repeater {
                model: root.geo.cells
                delegate: Shape {
                    id: cell
                    required property var modelData
                    required property int index
                    property real lit: root.count > 0 && index === root.safeIndex ? 1 : 0
                    Behavior on lit {
                        enabled: !root.rapid
                        NumberAnimation { duration: root.theme.cellDuration }
                    }
                    anchors.fill: parent
                    visible: lit > 0
                    preferredRendererType: root.renderer
                    ShapePath {
                        strokeColor: root.withAlpha(root.accent, root.theme.cellStrokeAlpha * cell.lit)
                        strokeWidth: root.theme.cellStrokeWidth
                        joinStyle: ShapePath.RoundJoin
                        fillGradient: RadialGradient {
                            centerX: root.theme.cx
                            centerY: root.theme.cy
                            centerRadius: root.theme.cellGradientRadius
                            focalX: centerX
                            focalY: centerY
                            GradientStop { position: 0.25; color: root.withAlpha(root.accent, root.theme.cellAlphaInner * cell.lit) }
                            GradientStop { position: 1.0; color: root.withAlpha(root.accent, root.theme.cellAlphaOuter * cell.lit) }
                        }
                        PathSvg { path: cell.modelData.path }
                    }
                }
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: root.renderer
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: root.theme.dividerColor
                    strokeWidth: 1
                    PathSvg { path: root.geo.dividers }
                }
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: root.renderer
                ShapePath {
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    fillGradient: LinearGradient {
                        x1: 0
                        y1: root.theme.topY
                        x2: 0
                        y2: root.theme.topY + root.theme.triH
                        GradientStop { position: 0; color: Qt.rgba(1, 1, 1, root.theme.edgeStartAlpha) }
                        GradientStop { position: 1; color: Qt.rgba(1, 1, 1, root.theme.edgeEndAlpha) }
                    }
                    PathSvg { path: root.theme.edgePath }
                }
            }
        }

        Repeater {
            model: root.geo.cells
            delegate: Item {
                id: slot
                required property var modelData
                required property int index
                readonly property var entry: root.entries[index]
                readonly property bool selected: index === root.safeIndex && entry !== undefined
                readonly property real px: root.theme.iconSize * root.u * root.iconFit
                property real zoom: selected ? root.theme.selectedScale : 1
                property real lift: selected ? root.theme.selectedLift * root.u : 0
                Behavior on zoom {
                    enabled: !root.rapid
                    NumberAnimation {
                        duration: root.theme.zoomDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: root.theme.zoomCurve
                    }
                }
                Behavior on lift {
                    enabled: !root.rapid
                    NumberAnimation { duration: root.theme.zoomDuration }
                }

                x: modelData.cx * root.u
                y: modelData.cy * root.u
                width: 0
                height: 0

                Shape {
                    id: halo
                    width: slot.px * root.theme.haloFactor
                    height: width
                    x: -width / 2
                    y: -slot.lift - height / 2
                    opacity: slot.selected ? 1 : 0
                    visible: opacity > 0
                    preferredRendererType: root.renderer
                    Behavior on opacity {
                        enabled: !root.rapid
                        NumberAnimation { duration: root.theme.zoomDuration }
                    }
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: RadialGradient {
                            centerX: halo.width / 2
                            centerY: halo.height / 2
                            centerRadius: halo.width / 2
                            focalX: centerX
                            focalY: centerY
                            GradientStop { position: 0.3; color: root.withAlpha(root.accent, root.theme.haloAlpha) }
                            GradientStop { position: 1.0; color: root.withAlpha(root.accent, 0) }
                        }
                        PathSvg { path: root.theme.circleAt(halo.width / 2, halo.height / 2, halo.width / 2) }
                    }
                }

                Kirigami.Icon {
                    id: icon
                    visible: slot.entry !== undefined
                    source: slot.entry ? slot.entry.icon : ""
                    width: slot.px * slot.zoom
                    height: width
                    x: -width / 2
                    y: -slot.lift - height / 2
                    opacity: slot.selected ? 1 : root.theme.idleOpacity
                    Behavior on opacity {
                        enabled: !root.rapid
                        NumberAnimation { duration: root.theme.zoomDuration }
                    }
                }

                Rectangle {
                    visible: slot.entry !== undefined && slot.entry.group > 1
                    readonly property real k: icon.width / root.theme.iconSize
                    width: root.theme.badgeSize * root.u * Math.max(0.75, root.iconFit)
                    height: width
                    radius: width / 2
                    color: root.theme.badgeBg
                    x: 21.5 * k - width / 2
                    y: -slot.lift - 19.5 * k - height / 2
                    Text {
                        anchors.centerIn: parent
                        text: slot.entry ? slot.entry.group : ""
                        color: root.theme.badgeText
                        font.pixelSize: Math.max(8, Math.round(root.theme.badgeFont * root.u * Math.max(0.75, root.iconFit)))
                        font.bold: true
                    }
                }
            }
        }

        CenterPreview {
            theme: root.theme
            entry: root.current
            u: root.u
            screenAspect: root.screenAspect
            accent: root.accent
            rapid: root.rapid
            selectedKey: root.safeIndex
            visible: root.count > 0
            x: root.theme.cx * root.u - width / 2
            y: (root.theme.cy - root.theme.inR * root.theme.innerScale + root.theme.thumbTopGap) * root.u
        }

        Rectangle {
            id: pill
            visible: root.count > 0
            width: root.theme.titleWidth * root.u
            height: titleText.implicitHeight + root.theme.titlePadV * 2 * root.u
            x: root.theme.cx * root.u - width / 2
            y: (root.theme.topY + root.theme.triH + root.theme.titleGap) * root.u
            radius: root.theme.titleRadius * root.u
            color: root.theme.pillBg
            border.width: 1
            border.color: root.theme.pillBorder

            NumberAnimation {
                id: titleFade
                target: pill
                property: "opacity"
                from: 0.2
                to: 1
                duration: root.theme.fadeDuration
                easing.type: Easing.OutQuad
            }

            Text {
                id: titleText
                anchors.centerIn: parent
                width: parent.width - root.theme.titlePadH * 2 * root.u
                text: root.current ? root.current.title : ""
                color: root.theme.titleColor
                font.pixelSize: Math.max(9, Math.round(root.theme.titleFont * root.u))
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                maximumLineCount: 1
                textFormat: Text.PlainText
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: root.theme.mouseHover
        acceptedButtons: root.theme.mouseClick ? Qt.LeftButton : Qt.NoButton

        property real startX: -1
        property real startY: -1
        property bool armed: false

        function cellAt(mx, my) {
            return root.theme.cellAt(mx / root.u, my / root.u, root.count);
        }

        onPositionChanged: (m) => {
            if (!root.theme.mouseHover)
                return;
            if (startX < 0) {
                startX = m.x;
                startY = m.y;
                return;
            }
            if (!armed) {
                var dx = m.x - startX, dy = m.y - startY;
                if (dx * dx + dy * dy < root.theme.hoverArmDistance * root.theme.hoverArmDistance)
                    return;
                armed = true;
            }
            var s = cellAt(m.x, m.y);
            if (s >= 0 && s < root.count && s !== root.safeIndex)
                root.indexRequested(s);
        }

        onClicked: (m) => {
            var s = cellAt(m.x, m.y);
            if (s >= 0 && s < root.count)
                root.activateRequested(s);
            else if (s === -1 && root.count > 0)
                root.activateRequested(root.safeIndex);
        }

        onWheel: (w) => {
            if (root.theme.mouseWheel)
                root.stepRequested(w.angleDelta.y > 0 ? -1 : 1);
        }
    }
}
