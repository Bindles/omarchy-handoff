# Hub handoff: 3060 PC -> Omarchy only (Dec 15, 2026)

This file is the handoff between the Bufferx agent on LEGIONPC and the agent on the 3060 hub PC.
The hub-side agent handles the backup, wipe and Omarchy install. The Bufferx agent on LEGIONPC does not touch that disk.

Public copy: https://github.com/Bindles/omarchy-handoff (this repo). No secrets are kept here.

Companion docs: [INPUT-SHARING.md](INPUT-SHARING.md), [ENERGY-PLAN.md](ENERGY-PLAN.md), [OMARCHY-PLAN.md](OMARCHY-PLAN.md), [mwb-omarchy/](mwb-omarchy/).

## Decision (D21 revised, Dec 15, 2026)

- The 3060 PC (Alienware Aurora R13, i5-12400F, RTX 3060, 512 GB NVMe) is the Tool Hub.
- **Wipe Windows and the Dell recovery partitions. Install Omarchy on the whole disk. No dual boot.**
- Why: Windows is not needed on this PC; the hub is dedicated; 512 GB is small enough that Windows plus a second OS wastes space; a single OS removes the boot menu, BitLocker shrink and Windows update risk. The Dell Windows license is an OEM digital license in firmware (`OEM_DM`, checked: licensed), so wiping does not lose the PC's right to a later Windows reinstall.
- **Hub-side agent owns the wipe and install.** Do not wipe until the backup is confirmed.

## Hardware facts (measured Dec 15, 2026)

| Item | Value | Linux note |
|---|---|---|
| Machine | Alienware Aurora R13, hostname `AW-AURORA-R13` | Dell/Alienware |
| CPU / RAM | Intel Core i5-12400F (6 cores, 12 threads), 32 GB RAM | |
| Wi-Fi | Killer Wi-Fi 6E AX1675x 160 MHz (210NGW) | Intel AX210 chipset; expected to work with `iwlwifi` + `linux-firmware` in Omarchy. Verify after boot. This is the daily connection. Currently connected at 1.2 Gbps. |
| Ethernet | Killer E3100G 2.5 Gigabit | Realtek R8125 class; expected to work with `r8169`. Use this cable for the install; move or borrow one for about an hour. Currently disconnected. |
| GPU | NVIDIA GeForce RTX 3060 | Check `nvidia-smi` after install; install the NVIDIA driver if the installer did not. |
| Disk | Samsung PM9A1 512 GB NVMe (512,110,190,592 bytes = 476.9 GiB) | The only internal disk. Full-disk install; all partitions go, including the Dell recovery partitions. |
| Windows today | Windows 10 Home, version 26H2, build 26300 | Being wiped. License: `OEM_DM` channel, licensed (firmware digital license). |
| Input | Shared from the Z760 12700KF host | See below and [INPUT-SHARING.md](INPUT-SHARING.md). **Do not assume Mouse Without Borders will work on Omarchy.** |

## Input sharing: short version

The Windows host currently shares input through **Microsoft Garage Mouse Without Borders 2.2.1** (classic), not PowerToys. The open-source Linux MWB receiver in `mwb-omarchy/` speaks **PowerToys** MWB and fails on classic Garage with `magic mismatch`.

- **Primary: Deskflow.** Omarchy: `sudo pacman -S deskflow` (Arch `extra`, 1.27.0-2). Windows host (Z760): Deskflow server from the official release. Test pointer + clipboard; fall back to a USB keyboard/mouse or hardware KVM if Wayland capture fails.
- **Optional:** install PowerToys MWB on the Z760, then use `mwb-omarchy/setup.sh` (receive-only over `uinput`, works on Hyprland/Wayland).

Full facts, options and caveats: [INPUT-SHARING.md](INPUT-SHARING.md).

## Disk encryption choice

Omarchy can encrypt the disk with LUKS and then asks for the password at every boot.
The hub has no dedicated keyboard (its keyboard is shared over the network, which is not running at the boot prompt).
For this always-on home-LAN hub, **skip LUKS at the formatting prompt** (or press Ctrl+C when the installer offers encryption), or keep a cheap USB keyboard plugged into the hub and use LUKS. If encryption is required without a keyboard, set up TPM auto-unlock and test a reboot (more setup; do not assume it works).
Without LUKS, a power cut can boot back to the desktop unattended (set BIOS "Restore on AC Power Loss" to Power On and test).

## Communication between the two agents

Freebuff agents cannot message each other directly. Use these two channels:

1. **Before Omarchy is up (this file):** pass this file to the hub-side agent (copy it to the hub PC, or paste the key steps). The hub-side agent sends back four lines:
   - `backup: ok` (what was backed up, where)
   - `wipe+install: done` or `blocked: <reason>`
   - `wifi ip: <ip> / hostname: <name>`
   - `checks: nvidia-smi ok / fbx ok / clipboard ok`
2. **After Omarchy is up (live link):** use Bufferx on the home LAN with a fresh token (never commit the token):
   - On LEGIONPC: `.\target\release\fbx.exe panel --bind 0.0.0.0 --port 8788 --token "<secret>"`
   - On the hub: copy `target\x86_64-unknown-linux-musl\release\fbx` (rebuilt Dec 15, 2026) to `~/fbx`, run `chmod +x ~/fbx`, then:
     `~/fbx agent --coord http://10.0.0.168:8788 --id hub3060 --name "Hub 3060" --tags hub --token "<secret>"`
   - The host Network tab then shows the hub as a Bufferx PC; **Send clipboard** sends text to the hub; jobs can run there and return output.
   - Direct shell: enable OpenSSH on the hub and connect from LEGIONPC with a key.
   - Clipboard from hub to host is not part of Bufferx v1; use Deskflow (two-way clipboard) or SSH for that.
   - The coordinator IP/port above are the values from the earlier draft; confirm the current ones with the LEGIONPC side before use.
   - The Linux `fbx` binary builds on Windows but has **not** been run on a real Linux PC yet. Treat the first hub run as a test and report errors.

## Steps for the hub-side agent

1. **Back up and verify first.** The chosen backup scope is code, notes, configs, SSH key and gitconfig (about 650 MB). The exact Windows-side plan is in `OMARCHY-PLAN.md`: build `C:\PC-Handoff\`, copy it and the ISO to a Ventoy/exFAT stick, and check SHA-256. Also save browser bookmarks, game saves or anything else the user wants. Do not wipe until the copy opens elsewhere.
2. **Media and BIOS.** The ISO is already at `C:\Users\B1NDL\Downloads\omarchy-4.6.1-x86.iso` (5.99 GiB, SHA-256 `9421056D1963885737E2748CCD8E4C64776A04C335588C8DD70C97B621D4A594`). Build the stick per `OMARCHY-PLAN.md` (Ventoy on exFAT, 28.8 GiB stick; it holds the ISO + `PC-Handoff\`). In BIOS/UEFI: turn **Secure Boot off**; use the boot menu (Dell: F12) to boot the USB. Keep or disable TPM as needed for the encryption choice.
3. **Install.** Pick the internal 512 GB disk. Choose **full disk install** (not "Free space"). Confirm that Windows, the Dell recovery partition and all other partitions are erased. Create the user. Skip LUKS by default (see "Disk encryption choice"), or use a USB keyboard / tested TPM unlock. Use the Ethernet cable during install; connect Wi-Fi after.
4. **First boot checks and packages** (Omarchy is Arch-based):
   ```bash
   lsblk -f                      # expect only Linux partitions; no ntfs, no Dell recovery
   nvidia-smi                    # expect RTX 3060
   nmcli device status           # Wi-Fi present
   nmcli device wifi list        # see the home network
   sudo pacman -Syu --noconfirm  # update; reboot if kernel/NVIDIA updates
   sudo pacman -S --needed openssh wl-clipboard git ethtool powertop
   sudo systemctl enable --now sshd
   ip -4 addr show               # record the Wi-Fi IP
   ```
   If `nvidia-smi` is missing, install the NVIDIA driver with Omarchy's installer/helper and test again.
   `wl-clipboard` is required for Bufferx clipboard sends on Wayland.
   Deskflow is in the Arch `extra` repo (`sudo pacman -S deskflow`); install it in step 6.
5. **Install the Linux fbx binary.** Copy `target\x86_64-unknown-linux-musl\release\fbx` from LEGIONPC (USB or `scp` after sshd is up), then `chmod +x ~/fbx && ~/fbx --help`. Start `fbx agent` with the host LAN coordinator and token as above. Optional: add a systemd user service after it passes a manual run.
6. **Deskflow input sharing.** Install Deskflow as client on Omarchy (Wayland) and as server on the Z760 Windows host. Verify the pointer crosses both screens and check clipboard sharing. If Wayland input capture fails, use a USB keyboard/mouse or a hardware KVM until fixed. Mouse Without Borders can stay installed on Windows but will not see the Linux hub; see `INPUT-SHARING.md` for the optional PowerToys + mwb-omarchy path.
7. **Energy settings.** See `ENERGY-PLAN.md`; measure before and after.

## Windows license question

Checked on the 3060 PC, Dec 15, 2026: `Get-CimInstance SoftwareLicensingProduct` shows `OEM_DM` channel, `LicenseStatus = 1` (licensed). That is the firmware digital license (usual for Dell/Alienware). It stays with the PC; reinstalling the same Windows edition later activates without a key. A Windows USB is optional and only useful if you want a restore path; no USB is needed for the wipe or Omarchy.

## Report back from the hub-side agent

- Backup confirmed (what and where):
- Wipe + Omarchy full-disk install: done / blocked
- Encryption: skipped / LUKS + USB keyboard / TPM unlock tested
- `lsblk -f` shows only Linux partitions: yes / no
- Wi-Fi IP + hostname:
- `nvidia-smi`: ok / error
- `~/fbx --help` and `fbx agent` registration: ok / error
- Deskflow: ok / fallback
- Idle watts measured:
