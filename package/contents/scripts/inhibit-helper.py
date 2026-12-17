#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sarp Eğilmez
# SPDX-License-Identifier: GPL-3.0-or-later
"""Lightweight D-Bus inhibition holder for Koffee (screen-only or sleep-only)."""

import os
import signal
import subprocess
import sys
import time

APP_NAME = "Koffee"
POLICY_INTERRUPT_SESSION = 1       # Sleep / suspend
POLICY_CHANGE_SCREEN_SETTINGS = 4  # Screen off / dim / lock


def pid_file_path() -> str:
    runtime_dir = os.environ.get("XDG_RUNTIME_DIR") or f"/tmp/koffee-{os.getuid()}"
    os.makedirs(runtime_dir, mode=0o700, exist_ok=True)
    return os.path.join(runtime_dir, "net.sarpegilmez.koffee.pid")


def stop_existing() -> None:
    pfile = pid_file_path()
    if not os.path.exists(pfile):
        return
    try:
        with open(pfile, "r", encoding="utf-8") as fh:
            pid = int(fh.read().strip())
    except (OSError, ValueError):
        try:
            os.unlink(pfile)
        except OSError:
            pass
        return

    try:
        os.kill(pid, signal.SIGTERM)
        for _ in range(20):
            try:
                os.kill(pid, 0)
            except ProcessLookupError:
                break
            time.sleep(0.05)
    except ProcessLookupError:
        pass
    except PermissionError:
        pass

    try:
        os.unlink(pfile)
    except OSError:
        pass


def start_detached(mode: str) -> None:
    stop_existing()
    subprocess.Popen(
        [sys.executable, os.path.abspath(__file__), "hold", mode],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
        close_fds=True,
    )


def _hold_with_python_dbus(mode: str) -> None:
    import dbus

    bus = dbus.SessionBus()
    releases = []

    if mode == "screen":
        try:
            ss_obj = bus.get_object("org.freedesktop.ScreenSaver", "/ScreenSaver")
            ss = dbus.Interface(ss_obj, "org.freedesktop.ScreenSaver")
            cookie = ss.Inhibit(APP_NAME, "Keeping screen on via Koffee")
            releases.append(lambda c=cookie: ss.UnInhibit(c))
        except dbus.DBusException:
            pass

        try:
            pa_obj = bus.get_object(
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "/org/kde/Solid/PowerManagement/PolicyAgent",
            )
            pa = dbus.Interface(pa_obj, "org.kde.Solid.PowerManagement.PolicyAgent")
            cookie = pa.AddInhibition(
                dbus.UInt32(POLICY_CHANGE_SCREEN_SETTINGS),
                APP_NAME,
                "Keeping screen on via Koffee",
            )
            releases.append(lambda c=cookie: pa.ReleaseInhibition(c))
        except dbus.DBusException:
            pass
    elif mode == "sleep":
        try:
            pm_obj = bus.get_object(
                "org.freedesktop.PowerManagement.Inhibit",
                "/org/freedesktop/PowerManagement/Inhibit",
            )
            pm = dbus.Interface(pm_obj, "org.freedesktop.PowerManagement.Inhibit")
            cookie = pm.Inhibit(APP_NAME, "Inhibiting sleep via Koffee")
            releases.append(lambda c=cookie: pm.UnInhibit(c))
        except dbus.DBusException:
            pass

        try:
            pa_obj = bus.get_object(
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "/org/kde/Solid/PowerManagement/PolicyAgent",
            )
            pa = dbus.Interface(pa_obj, "org.kde.Solid.PowerManagement.PolicyAgent")
            cookie = pa.AddInhibition(
                dbus.UInt32(POLICY_INTERRUPT_SESSION),
                APP_NAME,
                "Inhibiting sleep via Koffee",
            )
            releases.append(lambda c=cookie: pa.ReleaseInhibition(c))
        except dbus.DBusException:
            pass

    def cleanup(_signum=None, _frame=None):
        for fn in releases:
            try:
                fn()
            except Exception:
                pass
        pfile = pid_file_path()
        try:
            if os.path.exists(pfile):
                with open(pfile, "r", encoding="utf-8") as fh:
                    if fh.read().strip() == str(os.getpid()):
                        os.unlink(pfile)
        except OSError:
            pass
        sys.exit(0)

    signal.signal(signal.SIGTERM, cleanup)
    signal.signal(signal.SIGINT, cleanup)

    while True:
        signal.pause()


def _hold_with_gio(mode: str) -> None:
    from gi.repository import Gio, GLib

    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    releases = []

    if mode == "screen":
        try:
            res = bus.call_sync(
                "org.freedesktop.ScreenSaver",
                "/ScreenSaver",
                "org.freedesktop.ScreenSaver",
                "Inhibit",
                GLib.Variant("(ss)", (APP_NAME, "Keeping screen on via Koffee")),
                GLib.VariantType("(u)"),
                Gio.DBusCallFlags.NONE,
                -1,
                None,
            )
            cookie = res.unpack()[0]
            releases.append(
                lambda c=cookie: bus.call_sync(
                    "org.freedesktop.ScreenSaver",
                    "/ScreenSaver",
                    "org.freedesktop.ScreenSaver",
                    "UnInhibit",
                    GLib.Variant("(u)", (c,)),
                    None,
                    Gio.DBusCallFlags.NONE,
                    -1,
                    None,
                )
            )
        except GLib.Error:
            pass

        try:
            res = bus.call_sync(
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "/org/kde/Solid/PowerManagement/PolicyAgent",
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "AddInhibition",
                GLib.Variant(
                    "(uss)",
                    (POLICY_CHANGE_SCREEN_SETTINGS, APP_NAME, "Keeping screen on via Koffee"),
                ),
                GLib.VariantType("(u)"),
                Gio.DBusCallFlags.NONE,
                -1,
                None,
            )
            cookie = res.unpack()[0]
            releases.append(
                lambda c=cookie: bus.call_sync(
                    "org.kde.Solid.PowerManagement.PolicyAgent",
                    "/org/kde/Solid/PowerManagement/PolicyAgent",
                    "org.kde.Solid.PowerManagement.PolicyAgent",
                    "ReleaseInhibition",
                    GLib.Variant("(u)", (c,)),
                    None,
                    Gio.DBusCallFlags.NONE,
                    -1,
                    None,
                )
            )
        except GLib.Error:
            pass
    elif mode == "sleep":
        try:
            res = bus.call_sync(
                "org.freedesktop.PowerManagement.Inhibit",
                "/org/freedesktop/PowerManagement/Inhibit",
                "org.freedesktop.PowerManagement.Inhibit",
                "Inhibit",
                GLib.Variant("(ss)", (APP_NAME, "Inhibiting sleep via Koffee")),
                GLib.VariantType("(u)"),
                Gio.DBusCallFlags.NONE,
                -1,
                None,
            )
            cookie = res.unpack()[0]
            releases.append(
                lambda c=cookie: bus.call_sync(
                    "org.freedesktop.PowerManagement.Inhibit",
                    "/org/freedesktop/PowerManagement/Inhibit",
                    "org.freedesktop.PowerManagement.Inhibit",
                    "UnInhibit",
                    GLib.Variant("(u)", (c,)),
                    None,
                    Gio.DBusCallFlags.NONE,
                    -1,
                    None,
                )
            )
        except GLib.Error:
            pass

        try:
            res = bus.call_sync(
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "/org/kde/Solid/PowerManagement/PolicyAgent",
                "org.kde.Solid.PowerManagement.PolicyAgent",
                "AddInhibition",
                GLib.Variant(
                    "(uss)",
                    (POLICY_INTERRUPT_SESSION, APP_NAME, "Inhibiting sleep via Koffee"),
                ),
                GLib.VariantType("(u)"),
                Gio.DBusCallFlags.NONE,
                -1,
                None,
            )
            cookie = res.unpack()[0]
            releases.append(
                lambda c=cookie: bus.call_sync(
                    "org.kde.Solid.PowerManagement.PolicyAgent",
                    "/org/kde/Solid/PowerManagement/PolicyAgent",
                    "org.kde.Solid.PowerManagement.PolicyAgent",
                    "ReleaseInhibition",
                    GLib.Variant("(u)", (c,)),
                    None,
                    Gio.DBusCallFlags.NONE,
                    -1,
                    None,
                )
            )
        except GLib.Error:
            pass

    def cleanup(_signum=None, _frame=None):
        for fn in releases:
            try:
                fn()
            except Exception:
                pass
        pfile = pid_file_path()
        try:
            if os.path.exists(pfile):
                with open(pfile, "r", encoding="utf-8") as fh:
                    if fh.read().strip() == str(os.getpid()):
                        os.unlink(pfile)
        except OSError:
            pass
        sys.exit(0)

    signal.signal(signal.SIGTERM, cleanup)
    signal.signal(signal.SIGINT, cleanup)

    while True:
        signal.pause()


def hold(mode: str) -> None:
    pfile = pid_file_path()
    with open(pfile, "w", encoding="utf-8") as fh:
        fh.write(f"{os.getpid()}\n")

    try:
        import dbus  # noqa: F401
        _hold_with_python_dbus(mode)
    except ImportError:
        _hold_with_gio(mode)


def main() -> int:
    if len(sys.argv) < 2:
        return 1

    action = sys.argv[1]
    if action == "stop":
        stop_existing()
        return 0
    if action == "start" and len(sys.argv) == 3 and sys.argv[2] in ("screen", "sleep"):
        start_detached(sys.argv[2])
        return 0
    if action == "hold" and len(sys.argv) == 3 and sys.argv[2] in ("screen", "sleep"):
        hold(sys.argv[2])
        return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
