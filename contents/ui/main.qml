// SPDX-FileCopyrightText: 2026 anugrandy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

KWin.TabBoxSwitcher {
    id: tabBox

    Theme { id: themeObj }
    AccentColors { id: accentsObj }

    property var entries: []

    Instantiator {
        id: collector
        model: tabBox.model
        delegate: QtObject {
            property var iconSource: model.icon
            property string iconName: {
                var ic = model.icon;
                if (typeof ic === "string")
                    return ic;
                if (ic && typeof ic.name === "string")
                    return ic.name;
                return "";
            }
            property string title: model.caption ? String(model.caption) : ""
            property var wid: model.windowId

            onIconSourceChanged: Qt.callLater(tabBox.rebuild)
            onIconNameChanged: Qt.callLater(tabBox.rebuild)
            onTitleChanged: Qt.callLater(tabBox.rebuild)
            onWidChanged: Qt.callLater(tabBox.rebuild)
        }
        onObjectAdded: tabBox.rebuild()
        onObjectRemoved: tabBox.rebuild()
    }

    function rebuild() {
        var list = [];
        var counts = ({});
        for (var i = 0; i < collector.count; ++i) {
            var o = collector.objectAt(i);
            if (!o)
                continue;
            var info = accentsObj.resolve(o.iconName, o.title);
            var ov = themeObj.iconOverride(o.title, o.iconName);
            counts[info.key] = (counts[info.key] || 0) + 1;
            list.push({
                icon: ov !== "" ? ov : o.iconSource,
                iconName: o.iconName,
                title: o.title,
                wid: o.wid,
                key: info.key,
                appName: info.name,
                accent: info.color,
                group: 0
            });
        }
        for (var j = 0; j < list.length; ++j)
            list[j].group = counts[list[j].key];
        entries = list;
    }

    function step(delta) {
        var n = collector.count;
        if (n <= 0)
            return;
        currentIndex = (((currentIndex + delta) % n) + n) % n;
    }

    function jumpTo(index) {
        if (index >= 0 && index < collector.count) {
            currentIndex = index;
            return true;
        }
        return false;
    }

    Instantiator {
        active: tabBox.visible
        delegate: PlasmaCore.Dialog {
            location: PlasmaCore.Types.Floating
            visible: true
            flags: Qt.Popup | Qt.X11BypassWindowManagerHint
            backgroundHints: PlasmaCore.Types.NoBackground
            x: tabBox.screenGeometry.x + tabBox.screenGeometry.width * 0.5 - dialogMainItem.width * 0.5
            y: tabBox.screenGeometry.y + tabBox.screenGeometry.height * 0.5 - dialogMainItem.height * 0.5

            mainItem: FocusScope {
                id: dialogMainItem

                focus: true

                readonly property real fitW: Math.min(
                    Kirigami.Units.gridUnit * themeObj.sizeGridUnits,
                    tabBox.screenGeometry.width * themeObj.maxScreenWidth,
                    tabBox.screenGeometry.height * themeObj.maxScreenHeight * themeObj.canvasW / themeObj.canvasH)
                width: Math.round(fitW)
                height: Math.round(fitW * themeObj.canvasH / themeObj.canvasW)

                VShape {
                    anchors.fill: parent
                    theme: themeObj
                    entries: tabBox.entries
                    count: collector.count
                    currentIndex: tabBox.currentIndex
                    screenAspect: tabBox.screenGeometry.width / tabBox.screenGeometry.height
                    visible: collector.count > 0
                    onIndexRequested: (index) => tabBox.currentIndex = index
                    onActivateRequested: (index) => tabBox.model.activate(index)
                    onStepRequested: (delta) => tabBox.step(delta)
                }

                Text {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.largeSpacing * 2
                    visible: collector.count === 0
                    horizontalAlignment: Text.AlignHCenter
                    color: themeObj.nameColor
                    font.pixelSize: Kirigami.Units.gridUnit * 1.2
                    text: i18ndc("kwin", "@info:placeholder no entries in the task switcher", "No open windows")
                }

                Keys.onPressed: (event) => {
                    if (!themeObj.handleKeys || collector.count <= 0)
                        return;
                    if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
                        tabBox.step(-1);
                    } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
                        tabBox.step(1);
                    } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                        if (!tabBox.jumpTo(event.key - Qt.Key_1))
                            return;
                    } else if (event.key === Qt.Key_0) {
                        if (!tabBox.jumpTo(9))
                            return;
                    } else {
                        return;
                    }
                    event.accepted = true;
                }
            }

            onSceneGraphError: () => {
            }
        }
    }
}
