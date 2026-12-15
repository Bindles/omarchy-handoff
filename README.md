# START HERE - 3060 Hub (Alienware Aurora R13) Omarchy handoff

Public handoff for the PC `AW-AURORA-R13` ("3060 PC" / Tool Hub). A new agent on this PC should read this file first.

- Owner: Bindles (https://github.com/Bindles)
- Repo: https://github.com/Bindles/omarchy-handoff
- Status when written (Dec 15, 2026): Windows still installed; backup/wipe not started yet. **Ask the user before any destructive step.**
- Update (Dec 15, 2026): backup pushed to `Bindles/wipe-backup-2026-12-15`; Omarchy 4.6.1 ISO verified and written to the USB stick as a raw ISO (not Ventoy). After the install, follow [POST-INSTALL.md](POST-INSTALL.md).

## What this PC becomes

Omarchy only, whole disk. Windows and all Dell recovery partitions are deleted. No dual boot. This PC is the always-on Tool Hub on the home LAN.

Hardware: Alienware Aurora R13, Intel i5-12400F, 32 GB RAM, NVIDIA RTX 3060, Samsung PM9A1 512 GB NVMe (only internal disk), Killer Wi-Fi 6E AX1675x, Killer E3100G 2.5G Ethernet.

## Read the docs

| File | What it covers |
|---|---|
| [POST-INSTALL.md](POST-INSTALL.md) | Checklist right after the wipe: network, first update, Secure Boot, restore from GitHub. |
| [HUB-HANDOFF.md](HUB-HANDOFF.md) | Main handoff: decision, hardware, encryption, communication, install steps, first-boot checks, Bufferx `fbx`, Deskflow, license, report-back. |
| [INPUT-SHARING.md](INPUT-SHARING.md) | Verified mouse/keyboard sharing facts: classic Garage MWB vs PowerToys, Deskflow, optional mwb-omarchy. |
| [ENERGY-PLAN.md](ENERGY-PLAN.md) | Always-on hub energy plan: measure, low-risk settings, suspend/Wake-on-LAN, other loads. |
| [OMARCHY-PLAN.md](OMARCHY-PLAN.md) | Step-by-step backup + Ventoy stick + full-disk wipe install + restore (`PC-Handoff`, `map.json`, `import.sh`). |
| [mwb-omarchy/](mwb-omarchy/) | Optional Mouse Without Borders receiver for Omarchy. Works only if the Windows host runs **PowerToys** MWB (see below). |

## Facts to know before you act (verified Dec 15, 2026)

- **Input sharing:** the Windows host currently shares input through **Microsoft Garage Mouse Without Borders 2.2.1** (classic), not PowerToys. The Linux client `mwb-linux` does **not** support the classic app (`magic mismatch`). Use **Deskflow** (Omarchy: `sudo pacman -S deskflow`; Windows host: Deskflow server) as the primary plan. `mwb-omarchy/` is optional and works only with PowerToys MWB on Windows. Details: INPUT-SHARING.md.
- **No keyboard at boot:** the hub has no dedicated keyboard. Omarchy 4.6+ **always** encrypts the disk (LUKS); the old unencrypted option is gone, and Ctrl+C at the disk prompt aborts the install. Keep a USB keyboard (wired or 2.4 GHz; not Bluetooth) plugged in for the installer and first boot. After first boot, enable **Setup > Security > Passwordless Login** (Next boot / Next 3 boots / Always) so it reboots without a password. While on, the unlock key is in the boot image and travels with the PC; turn it off when not needed.
- **Full disk only:** Disk 0 (Samsung PM9A1 512 GB) is the only internal disk. Full-disk install erases Windows and the Dell recovery partitions. Get the user's confirmation first.
- **Network:** Wi-Fi = Killer AX1675x (Intel AX210; `iwlwifi`), Ethernet = Killer E3100G (Realtek R8125 class; `r8169`). Use Ethernet for install; Wi-Fi after.
- **License:** Windows is `OEM_DM` (digital license in firmware), licensed. Wiping keeps the right to reinstall the same edition later.
- **Secrets:** never commit a Bufferx token, MWB security key, Wi-Fi password or SSH private key to this repo. Use `<secret>` placeholders.

## If you just installed Omarchy

Follow [POST-INSTALL.md](POST-INSTALL.md) in order:

1. Network: Ethernet, or Wi-Fi with `Super + Ctrl + N`.
2. First update: `omarchy update` (not `sudo pacman -Syu`).
3. Secure Boot: optional; use `Setup > Security > Secure Boot` if `omarchy boot backend` prints `limine`.
4. Restore from GitHub: this repo to `~/handoff`, `Bindles/wipe-backup-2026-12-15` to `~/wipe-backup`, and code repos to `~/projects`.

Then read `HUB-HANDOFF.md` for first-boot checks (`nvidia-smi`, `nmcli`, `sshd`, packages), Deskflow input sharing, and joining Bufferx as `hub3060`.

## Optional: Mouse Without Borders receiver

`mwb-omarchy/` installs `lucky-verma/mwb-linux` in receive-only mode through `uinput` (works on Hyprland/Wayland). It needs **PowerToys MWB** on the Windows host, not the classic Microsoft Garage app. Do not use it as-is with Microsoft Garage MWB 2.2.1. See `mwb-omarchy/README.md`.
