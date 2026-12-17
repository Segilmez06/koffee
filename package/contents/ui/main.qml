/*
    SPDX-FileCopyrightText: 2026 Sarp Eğilmez
    SPDX-License-Identifier: GPL-3.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.batterymonitor as BatteryMonitor

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    BatteryMonitor.InhibitionControl {
        id: inhibitionControl
    }

    readonly property bool manuallyInhibited: inhibitionControl.isManuallyInhibited

    readonly property var activeAppInhibitions: {
        const list = inhibitionControl.requestedInhibitions ?? [];
        const active = [];
        for (let i = 0; i < list.length; ++i) {
            const item = list[i];
            if (item && item.active && item.allowed) {
                active.push(item);
            }
        }
        return active;
    }

    readonly property bool hasAppInhibition: activeAppInhibitions.length > 0 || (inhibitionControl.hasInhibition && !manuallyInhibited)
    readonly property bool hasAnyInhibition: manuallyInhibited || inhibitionControl.hasInhibition || activeAppInhibitions.length > 0

    Plasmoid.status: hasAnyInhibition ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus

    Plasmoid.icon: {
        if (manuallyInhibited) {
            return Qt.resolvedUrl("../icons/koffee-active.svg");
        }
        if (hasAppInhibition) {
            return Qt.resolvedUrl("../icons/koffee-app.svg");
        }
        return Qt.resolvedUrl("../icons/koffee-idle.svg");
    }

    toolTipMainText: {
        if (manuallyInhibited && hasAppInhibition) {
            return i18n("Keep Awake Active (Manual + Apps)");
        }
        if (manuallyInhibited) {
            return i18n("Keep Awake Active");
        }
        if (hasAppInhibition) {
            return i18n("Sleep Blocked by Application");
        }
        return i18n("Koffee");
    }

    toolTipSubText: {
        const lines = [];

        if (manuallyInhibited) {
            lines.push(i18n("Manual keep-awake is enabled. Click to turn off."));
        } else {
            lines.push(i18n("Click to keep the screen and system awake."));
        }

        if (activeAppInhibitions.length > 0) {
            const appNames = [];
            for (let i = 0; i < activeAppInhibitions.length; ++i) {
                const entry = activeAppInhibitions[i];
                const name = entry.prettyName || entry.appName || i18n("Unknown application");
                if (entry.reason && entry.reason.length > 0) {
                    appNames.push(i18n("%1 (%2)", name, entry.reason));
                } else {
                    appNames.push(name);
                }
            }
            lines.push(i18n("Blocked by: %1", appNames.join(", ")));
            lines.push(i18n("Manage app blocks in Power and Battery."));
        } else if (hasAppInhibition) {
            lines.push(i18n("An application is currently blocking sleep."));
            lines.push(i18n("Manage app blocks in Power and Battery."));
        }

        if (inhibitionControl.isManuallyInhibitedError) {
            lines.push(i18n("Failed to update keep-awake state."));
        }

        return lines.join("\n");
    }

    function toggleManualInhibition() {
        if (manuallyInhibited) {
            inhibitionControl.uninhibit();
        } else {
            inhibitionControl.inhibit(i18n("Manually kept awake via Koffee"));
        }
    }

    Connections {
        target: Plasmoid
        function onActivated() {
            root.toggleManualInhibition();
        }
    }

    fullRepresentation: MouseArea {
        id: representation

        activeFocusOnTab: true
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        Layout.minimumWidth: Kirigami.Units.iconSizes.small
        Layout.minimumHeight: Kirigami.Units.iconSizes.small
        Layout.preferredWidth: Kirigami.Units.iconSizes.medium
        Layout.preferredHeight: Kirigami.Units.iconSizes.medium

        Accessible.name: root.toolTipMainText
        Accessible.description: root.toolTipSubText
        Accessible.role: Accessible.Button

        onClicked: Plasmoid.activated()

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                Plasmoid.activated();
                event.accepted = true;
            }
        }

        Kirigami.Icon {
            anchors.fill: parent
            source: Plasmoid.icon
            active: representation.containsMouse
            isMask: true
            color: root.manuallyInhibited ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
        }
    }
}
