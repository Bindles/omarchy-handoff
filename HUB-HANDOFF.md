# Hub handoff: 3060 PC -> Omarchy only (Dec 15, 2026)

This file is the handoff between the Bufferx agent on LEGIONPC and the agent on the 3060 hub PC.
The hub-side agent handles the backup, wipe and Omarchy install. The Bufferx agent on LEGIONPC does not touch that disk.

Public copy: https://github.com/Bindles/omarchy-handoff (this repo). No secrets are kept here.

> **Update (Dec 15, 2026):** the backup is on GitHub (`Bindles/wipe-backup-2026-12-15`, private, and the handoff docs in this repo), and the USB stick holds the raw Omarchy 4.6.1 ISO (not Ventoy with `PC-Handoff/`). Restore from GitHub, not from the stick: follow [POST-INSTALL.md](POST-INSTALL.md). The Ventoy/`PC-Handoff`/`import.sh` parts of `OMARCHY-PLAN.md` are replaced. Use `omarchy update`, not `sudo pacman -Syu` (Omarchy blocks direct system upgrades).

Companion docs: [POST-INSTALL.md](POST-INSTALL.md), [INPUT-SHARING.md](INPUT-SHARING.md), [ENERGY-PLAN.md](ENERGY-PLAN.md), [OMARCHY-PLAN.md](OMARCHY-PLAN.md), [mwb-omarchy/](mwb-omarchy/).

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
| Windows today | Windows 11 Home, build 26300 (display version 26H2) | Being wiped. License: `OEM_DM` channel, licensed (firmware digital license). |
| Input | Shared from the Z760 12700KF host | See below and [INPUT-SHARING.md](INPUT-SHARING.md). **Do not assume Mouse Without Borders will work on Omarchy.** |

## Input sharing: short version

The Windows host currently shares input through **Microsoft Garage Mouse Without Borders 2.2.1** (classic), not PowerToys. The open-source Linux MWB receiver in `mwb-omarchy/` speaks **PowerToys** MWB and fails on classic Garage with `magic mismatch`.

- **Primary: Deskflow.** Omarchy: `sudo pacman -S deskflow` (Arch `extra`, 1.27.0-2). Windows host (Z760): Deskflow server from the official release. Test pointer + clipboard; fall back to a USB keyboard/mouse or hardware KVM if Wayland capture fails.
- **Optional:** install PowerToys MWB on the Z760, then use `mwb-omarchy/setup.sh` (receive-only over `uinput`, works on Hyprland/Wayland).

Full facts, options and caveats: [INPUT-SHARING.md](INPUT-SHARING.md).

## Disk encryption (always on in Omarchy 4.6+)

Correction (Dec 15, 2026): **Omarchy 4.6+ always installs with LUKS full-disk encryption. There is no unencrypted option.** The old "Ctrl+C to install without encryption" hint was removed in November 2026, and Ctrl+C at the disk confirmation now aborts the installer. The ISO here is 4.6.1. Sources: omarchy.org/manual/getting-started, omarchy.org/manual/security, omacom/omarchy-iso PR #619.

The hub has no dedicated keyboard (its keyboard is shared over the network, which is not running at the boot prompt). So:
- Keep a USB keyboard plugged into the hub for the installer and the first boot. Use a wired or 2.4 GHz keyboard; a Bluetooth keyboard cannot enter the disk password at boot.
- On first boot, the drive password is the same as the login password you set during install.
- After first boot, enable **Setup > Security > Passwordless Login** (also `omarchy agent takeover` if present in your build). Choose **Next boot**, **Next 3 boots**, or **Always**. It puts a disk unlock key into the boot image and boots straight to the desktop; run it again to turn it off and remove the key.
- Tradeoff: while Passwordless Login is on, the key travels with the machine, so encryption no longer protects it from theft. Turn it on only as long as needed.
- Set BIOS "Restore on AC Power Loss" to Power On, enable Passwordless Login, and test an unattended reboot.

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

1. **Back up and verify first.** The backup is on GitHub: `Bindles/wipe-backup-2026-12-15` (private; `PROJECT-MAP.md`, docs, Strata workspace, Tiny Iron design docs, encrypted secrets bundle) and the handoff docs in `Bindles/omarchy-handoff` (public). The chosen scope is code, notes, configs, SSH keys and gitconfig; browser data, game saves, models, downloads and the Strata app are excluded by default: ask the user before adding anything else. The old Windows-side plan in `OMARCHY-PLAN.md` (build `C:\PC-Handoff\`, copy it and the ISO to a Ventoy/exFAT stick) is replaced by the GitHub restore in [POST-INSTALL.md](POST-INSTALL.md) step 4. Do not wipe until the backup is confirmed on GitHub.
2. **Media and BIOS.** The ISO is already at `C:\Users\B1NDL\Downloads\omarchy-4.6.1-x86.iso` (5.99 GiB, SHA-256 `9421056D1963885737E2748CCD8E4C64776A04C335588C8DD70C97B621D4A594`). The USB stick (28.8 GiB) was written with the raw Omarchy 4.6.1 ISO, not Ventoy, and holds no backup files. In BIOS/UEFI: turn **Secure Boot off** (the USB stick cannot boot with it on); use the boot menu (Dell: F12) to boot the USB. Leave **TPM 2.0** on (Omarchy can use it for Secure Boot later).
3. **Install.** Have a USB keyboard plugged in, and the Ethernet cable connected. Pick the internal 512 GB disk and choose **full disk install** (not "Free space"). Confirm that Windows, the Dell recovery partition and all other partitions are erased. Create the user; the drive password is the same as the login password. Encryption is always on (LUKS); there is no unencrypted option and Ctrl+C aborts the installer. After first boot, follow [POST-INSTALL.md](POST-INSTALL.md): network, `omarchy update`, Secure Boot (optional), restore from GitHub. Set up Passwordless Login (Setup > Security > Passwordless Login) for unattended reboots (see "Disk encryption").
4. **First boot checks and packages** (Omarchy is Arch-based). Do step 1 and step 2 of [POST-INSTALL.md](POST-INSTALL.md) first (network, then `omarchy update`). Do **not** run `sudo pacman -Syu`: Omarchy blocks direct system upgrades; `omarchy update` takes a snapshot and runs migrations first.
   ```bash
   lsblk -f                      # expect only Linux partitions; no ntfs, no Dell recovery
   nvidia-smi                    # expect RTX 3060
   nmcli device status           # Wi-Fi present
   nmcli device wifi list        # see the home network
   omarchy update                # snapshot + update; reboot if kernel/NVIDIA updates
   omarchy pkg add ethtool powertop   # extra tools; git and wl-clipboard are already installed
   ip -4 addr show               # record the Wi-Fi IP
   ```
   If `nvidia-smi` is missing, install the NVIDIA driver with Omarchy's installer/helper and test again.
   `wl-clipboard` is already installed in Omarchy 4.6.1 (it is needed for Bufferx clipboard sends on Wayland).
   Deskflow is in the Arch `extra` repo (`omarchy pkg add deskflow`, or `sudo pacman -S deskflow`); install it in step 6.
   Omarchy enables a firewall (UFW) by default and blocks incoming connections. For SSH, use **Setup > Security > SSHD** (it authorizes your key, turns off password logins, and opens port 22). Do not enable `sshd` by hand. Only open 15100-15101/tcp on the trusted LAN if you use the optional MWB receiver.
5. **Install the Linux fbx binary.** Copy `target\x86_64-unknown-linux-musl\release\fbx` from LEGIONPC (USB or `scp` after sshd is up), then `chmod +x ~/fbx && ~/fbx --help`. Start `fbx agent` with the host LAN coordinator and token as above. Optional: add a systemd user service after it passes a manual run.
6. **Deskflow input sharing.** Install Deskflow as client on Omarchy (Wayland) and as server on the Z760 Windows host. Verify the pointer crosses both screens and check clipboard sharing. If Wayland input capture fails, use a USB keyboard/mouse or a hardware KVM until fixed. Mouse Without Borders can stay installed on Windows but will not see the Linux hub; see `INPUT-SHARING.md` for the optional PowerToys + mwb-omarchy path.
7. **Energy settings.** See `ENERGY-PLAN.md`; measure before and after.

## Windows license question

Checked on the 3060 PC, Dec 15, 2026: `Get-CimInstance SoftwareLicensingProduct` shows `OEM_DM` channel, `LicenseStatus = 1` (licensed). That is the firmware digital license (usual for Dell/Alienware). It stays with the PC; reinstalling the same Windows edition later activates without a key. A Windows USB is optional and only useful if you want a restore path; no USB is needed for the wipe or Omarchy.

## Report back from the hub-side agent

- Backup confirmed (what and where):
- Wipe + Omarchy full-disk install: done / blocked
- Encryption: LUKS (always on) / Passwordless Login: on (Next boot / Next 3 / Always) or off
- `lsblk -f` shows only Linux partitions: yes / no
- Wi-Fi IP + hostname:
- `nvidia-smi`: ok / error
- `~/fbx --help` and `fbx agent` registration: ok / error
- Deskflow: ok / fallback
- Idle watts measured:
