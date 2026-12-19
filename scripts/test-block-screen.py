#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sarp Eğilmez
# SPDX-License-Identifier: GPL-3.0-or-later
"""Hold a KDE Plasma screen-off (idle) inhibition for testing Koffee."""

import argparse
import signal
import sys
import time

import dbus

POLICY_CHANGE_SCREEN_SETTINGS = 4  # Screen off / dim / lock (idle)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Block screen off on KDE Plasma so Koffee becomes relevant and shows this script on hover."
    )
    parser.add_argument(
        "--name",
        default="Koffee Screen Test",
        help="Application name shown in Koffee hover tooltip (default: %(default)s)",
    )
    parser.add_argument(
        "--reason",
        default="Testing screen-off inhibition",
        help="Inhibition reason shown in Koffee hover tooltip (default: %(default)s)",
    )
    parser.add_argument(
        "--duration",
        type=float,
        default=0.0,
        help="Auto-release after N seconds (0 = hold until Ctrl+C)",
    )
    args = parser.parse_args()

    bus = dbus.SessionBus()
    releases = []

    try:
        pa_obj = bus.get_object(
            "org.kde.Solid.PowerManagement.PolicyAgent",
            "/org/kde/Solid/PowerManagement/PolicyAgent",
        )
        pa = dbus.Interface(pa_obj, "org.kde.Solid.PowerManagement.PolicyAgent")
        cookie = pa.AddInhibition(
            dbus.UInt32(POLICY_CHANGE_SCREEN_SETTINGS),
            args.name,
            args.reason,
        )
        releases.append(lambda c=cookie: pa.ReleaseInhibition(c))
    except dbus.DBusException as exc:
        print(f"Error: could not register PolicyAgent inhibition: {exc}", file=sys.stderr)
        return 1

    def cleanup(_signum=None, _frame=None) -> None:
        for fn in releases:
            try:
                fn()
            except Exception:
                pass
        print("\nReleased screen-off inhibition.")
        sys.exit(0)

    signal.signal(signal.SIGINT, cleanup)
    signal.signal(signal.SIGTERM, cleanup)

    print(f"Blocking screen off as '{args.name}' ({args.reason}).")
    print("Note: PowerDevil waits ~5s before surfacing new inhibitions in the tray.")
    if args.duration > 0:
        print(f"Holding for {args.duration:g}s...")
        time.sleep(args.duration)
        cleanup()
    else:
        print("Press Ctrl+C to stop.")
        while True:
            signal.pause()
    return 0


if __name__ == "__main__":
    sys.exit(main())
