// SPDX-FileCopyrightText: 2026 anugrandy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

Item {
    id: root

    required property var theme
    property var entry
    property real u: 1
    property real screenAspect: 1.78
    property color accent
    property bool rapid: false
    property int selectedKey: 0

    readonly property real thumbW: theme.thumbW * u
    readonly property real thumbH: thumbW / Math.max(1.5, Math.min(2.0, screenAspect))

    width: thumbW
    height: column.implicitHeight

    onSelectedKeyChanged: {
        if (rapid) {
            fade.stop();
            column.opacity = 1;
            shift.y = 0;
        } else {
            fade.restart();
        }
    }

    ParallelAnimation {
        id: fade
        NumberAnimation { target: column; property: "opacity"; from: 0.2; to: 1; duration: root.theme.fadeDuration; easing.type: Easing.OutQuad }
        NumberAnimation { target: shift; property: "y"; from: root.theme.shiftY * root.u; to: 0; duration: root.theme.fadeDuration; easing.type: Easing.OutQuad }
    }

    Column {
        id: column
        width: parent.width
        spacing: root.theme.nameGap * root.u
        transform: Translate { id: shift }

        Item {
            width: root.thumbW
            height: root.thumbH + bar.height

            Rectangle {
                width: parent.width
                height: root.thumbH
                radius: root.theme.thumbRadius * root.u
                color: root.theme.thumbBg
                border.width: 1
                border.color: root.theme.thumbBorder
            }

            Kirigami.Icon {
                visible: root.entry !== undefined
                source: root.entry ? root.entry.icon : ""
                width: root.thumbH * 0.42
                height: width
                x: (root.thumbW - width) / 2
                y: (root.thumbH - height) / 2
            }

            Loader {
                width: root.thumbW
                height: root.thumbH
                active: root.entry !== undefined
                sourceComponent: KWin.WindowThumbnail {
                    wId: root.entry ? root.entry.wid : 0
                }
            }

            Rectangle {
                id: bar
                y: root.thumbH
                width: root.thumbW
                height: Math.max(2, root.theme.thumbBar * root.u)
                radius: height / 2
                color: root.accent
            }
        }

        Text {
            width: root.theme.nameWidth * root.u
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.entry ? root.entry.appName : ""
            color: root.theme.nameColor
            font.pixelSize: Math.max(10, Math.round(root.theme.nameFont * root.u))
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            maximumLineCount: 1
            textFormat: Text.PlainText
        }
    }
}
