# Input sharing: mouse and keyboard (Dec 15, 2026)

Part of the [hub handoff](HUB-HANDOFF.md).

Earlier drafts said "Mouse Without Borders is Windows-only and will not work on Omarchy" and recommended Deskflow. A Linux MWB receiver does exist, but it does not fit this setup as-is. Verified facts:

- The hub PC runs **Microsoft Garage Mouse Without Borders 2.2.1.327** (the standalone classic app; processes `MouseWithoutBorders` and `MouseWithoutBordersHelper`). **PowerToys is not installed.**
- `lucky-verma/mwb-linux` (MIT, v0.6.4) is a native Linux MWB receiver. Source check: it implements only the PowerToys MWB crypto (PBKDF2-SHA512 with fixed salt/IV at 50,000 iterations for old PowerToys, or a per-connection random salt/IV at 100,000 iterations for PowerToys 0.101 and newer). Classic Garage MWB uses a different profile (PBKDF2-SHA1, SHA-256 magic).
- Issue #2 on that repo is the same setup: classic Garage 2.2.1.0327 gets `magic mismatch` at handshake. The author closed it and said the client was built and tested against PowerToys, and to switch to PowerToys. So classic Garage MWB does **not** work with mwb-linux.
- The Z760 host's MWB version was not checked from the hub side. It pairs with the hub's classic Garage MWB today, so treat it as classic until shown otherwise.

Options, in order:

1. **Deskflow (primary; works with what the Windows host has today).**
   - On Omarchy: `sudo pacman -S deskflow` (Arch `extra`, 1.27.0-2 on Dec 15, 2026; depends on `libei` and `libportal`).
   - On the Windows host (Z760): install Deskflow as server from the official release (deskflow.org or GitHub).
   - Server = Z760, client = Omarchy. Test pointer movement and clipboard both ways.
   - If Wayland input capture fails on Hyprland, fall back to a USB keyboard/mouse or a hardware KVM until it works.
2. **Optional: switch the Windows host to PowerToys MWB, then use `mwb-omarchy/`.**
   - Install PowerToys on the Z760. Quit the classic Microsoft Garage MWB first (both use ports 15100-15101). Then enable Mouse Without Borders and set the security key.
   - On Omarchy: `sudo bash mwb-omarchy/setup.sh` (from this repo or the stick backup). It installs mwb-linux in receive-only mode (Windows controls Omarchy) through `uinput`, which works on Hyprland/Wayland.
   - PowerToys 0.100.2 or older needs `legacy_crypto = true` in `~/.config/mwb/config.toml`.
   - Not tested end to end yet (no Linux or PowerToys host was available when it was written).
3. **Experimental only:** `NaveDanan/Mouse-Without-Borders-for-Linux` says it auto-detects four MWB crypto profiles, including the final Garage release. It is GTK4 + portal based and targets Ubuntu/GNOME. Not tested on Omarchy/Hyprland.
