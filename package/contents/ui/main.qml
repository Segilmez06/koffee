/*
    SPDX-FileCopyrightText: 2026 Sarp Eğilmez
    SPDX-License-Identifier: GPL-3.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid
import org.kde.plasma.private.batterymonitor as BatteryMonitor

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    // Mode: "both" | "screen" | "sleep"
    readonly property string mode: {
        const configured = Plasmoid.configuration.mode;
        if (configured === "both" || configured === "screen" || configured === "sleep") {
            return configured;
        }
        return "screen";
    }

    property bool helperInhibited: false
    property string helperMode: ""

    readonly property string helperScriptPath: {
        const url = Qt.resolvedUrl("../scripts/inhibit-helper.py").toString();
        return url.startsWith("file://") ? decodeURIComponent(url.slice(7)) : url;
    }

    BatteryMonitor.InhibitionControl {
        id: inhibitionControl
    }

    Plasma5Support.DataSource {
        id: helperRunner
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, _data) => {
            disconnectSource(sourceName);
        }
    }

    function shellQuote(arg) {
        return "'" + String(arg).replace(/'/g, "'\\''") + "'";
    }

    function runHelper(action, targetMode) {
        const parts = ["python3", shellQuote(helperScriptPath), shellQuote(action)];
        if (targetMode && targetMode.length > 0) {
            parts.push(shellQuote(targetMode));
        }
        helperRunner.connectSource(parts.join(" "));
    }

    function stopHelper() {
        if (helperInhibited || helperMode.length > 0) {
            runHelper("stop", "");
            helperInhibited = false;
            helperMode = "";
        }
    }

    function startHelper(targetMode) {
        runHelper("start", targetMode);
        helperInhibited = true;
        helperMode = targetMode;
    }

    function behaviorMatchesMode(behaviors, targetMode) {
        if (!behaviors || behaviors.length === 0) {
            return targetMode === "both";
        }
        const hasIdle = behaviors.indexOf("idle") !== -1;
        const hasSleep = behaviors.indexOf("sleep") !== -1;
        if (targetMode === "screen") {
            return hasIdle;
        }
        if (targetMode === "sleep") {
            return hasSleep;
        }
        return hasIdle || hasSleep;
    }

    readonly property bool manuallyInhibited: inhibitionControl.isManuallyInhibited || helperInhibited

    readonly property var activeAppInhibitions: {
        const list = inhibitionControl.requestedInhibitions ?? [];
        const active = [];
        for (let i = 0; i < list.length; ++i) {
            const item = list[i];
            if (!item || !item.active || !item.allowed) {
                continue;
            }
            if (item.appName === "Koffee") {
                continue;
            }
            if (behaviorMatchesMode(item.behaviors, root.mode)) {
                active.push(item);
            }
        }
        return active;
    }

    readonly property bool hasAppInhibition: activeAppInhibitions.length > 0
    readonly property bool hasAnyInhibition: manuallyInhibited || hasAppInhibition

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

    readonly property string modeLabel: {
        if (mode === "both") {
            return i18n("Inhibit Sleep and Keep Screen On");
        }
        if (mode === "sleep") {
            return i18n("Inhibit Sleep");
        }
        return i18n("Keep Screen On");
    }

    toolTipMainText: {
        if (manuallyInhibited && hasAppInhibition) {
            return i18n("%1 Active (Manual + Apps)", modeLabel);
        }
        if (manuallyInhibited) {
            return i18n("%1 Active", modeLabel);
        }
        if (hasAppInhibition) {
            if (mode === "screen") {
                return i18n("Screen Off Blocked by Application");
            }
            if (mode === "sleep") {
                return i18n("Sleep Blocked by Application");
            }
            return i18n("Power Saving Blocked by Application");
        }
        return i18n("Koffee");
    }

    toolTipSubText: {
        const lines = [];
        lines.push(i18n("Mode: %1", modeLabel));

        if (manuallyInhibited) {
            lines.push(i18n("Manual block is enabled. Click to turn off."));
        } else {
            lines.push(i18n("Click to enable manual block. Right-click to change mode."));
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
        }

        if (inhibitionControl.isManuallyInhibitedError) {
            lines.push(i18n("Failed to update keep-awake state."));
        }

        return lines.join("\n");
    }

    function enableManualInhibitionForMode(targetMode) {
        if (targetMode === "both") {
            stopHelper();
            inhibitionControl.inhibit(i18n("Manually kept awake via Koffee"));
        } else {
            if (inhibitionControl.isManuallyInhibited) {
                inhibitionControl.uninhibit();
            }
            startHelper(targetMode);
        }
    }

    function disableManualInhibition() {
        stopHelper();
        if (inhibitionControl.isManuallyInhibited) {
            inhibitionControl.uninhibit();
        }
    }

    function toggleManualInhibition() {
        if (manuallyInhibited) {
            disableManualInhibition();
        } else {
            enableManualInhibitionForMode(root.mode);
        }
    }

    function setMode(newMode) {
        if (newMode !== "both" && newMode !== "screen" && newMode !== "sleep") {
            return;
        }
        if (root.mode === newMode) {
            return;
        }
        const wasActive = root.manuallyInhibited;
        Plasmoid.configuration.mode = newMode;
        if (wasActive) {
            enableManualInhibitionForMode(newMode);
        }
    }

    Component.onCompleted: {
        // Clean up any leftover helper PID from a previous session
        runHelper("stop", "");
    }

    Component.onDestruction: {
        stopHelper();
    }

    PlasmaCore.ActionGroup {
        id: modeActionGroup
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Inhibit Sleep and Keep Screen On")
            icon.name: "preferences-system-power-management"
            checkable: true
            checked: root.mode === "both"
            actionGroup: modeActionGroup
            onTriggered: root.setMode("both")
        },
        PlasmaCore.Action {
            text: i18n("Keep Screen On")
            icon.name: "video-display"
            checkable: true
            checked: root.mode === "screen"
            actionGroup: modeActionGroup
            onTriggered: root.setMode("screen")
        },
        PlasmaCore.Action {
            text: i18n("Inhibit Sleep")
            icon.name: "system-suspend"
            checkable: true
            checked: root.mode === "sleep"
            actionGroup: modeActionGroup
            onTriggered: root.setMode("sleep")
        }
    ]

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
