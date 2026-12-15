# Energy plan (always-on hub, high bill)

Part of the [hub handoff](HUB-HANDOFF.md). The hub stays on, the monitor auto-shuts off, and the Z760 host shares the keyboard/mouse. The biggest waste is idle hours when no jobs run.

1. **Measure first.** Put a smart plug or wall meter on the hub. Record idle watts (desktop at login, monitor off, no jobs) and one day of kWh. Formula: `watts x 24 x 30 / 1000 = kWh/month`; at 40 W that is about 29 kWh/month, at 60 W about 43 kWh/month. Multiply by your own rate. Do the same for the Z760, which is likely the larger load.
2. **Low-risk settings now.**
   - Display off after 5-10 minutes (Omarchy/Hyprland idle config); monitor auto-off already helps; do not leave the monitor on.
   - `powerprofilesctl set power-saver` if `power-profiles-daemon` is present; otherwise use the Omarchy power profile control.
   - In BIOS: Restore on AC Power Loss = Power On (only after the no-LUKS/auto-boot path works); disable motherboard RGB and always-on USB charging if present.
   - Do not leave GPU jobs, browsers with video or unused containers running at idle.
   - Run `powertop` once to find devices waking the CPU; do not blindly apply every suggestion on a desktop.
3. **Overnight savings (bigger, do after basic hub works).**
   - Tool Hub jobs are human-started, so the hub can suspend overnight or when nobody works: a systemd timer can run `systemctl suspend` at a set time.
   - Wake options: **Wake-on-LAN over Ethernet** is reliable on the E3100G once an Ethernet cable is connected (test `ethtool` WoL and BIOS); **Wake-on-WLAN over Wi-Fi is not reliable** - do not depend on it. Without Ethernet, wake by a scheduled RTC alarm, a smart plug power cycle (set BIOS restore on power loss) or the power button.
   - Test that the hub wakes and reconnects Wi-Fi before relying on it; if the hub must answer jobs 24/7, keep it on and accept the idle cost.
   - Suspend for 12 hours a day can roughly halve the idle energy; the wall meter confirms the real saving.
4. **Other loads.** Put the Z760 host to sleep when idle, turn off monitors at the wall when not used, and check always-on consoles/TVs. The hub alone may not explain a high bill.
