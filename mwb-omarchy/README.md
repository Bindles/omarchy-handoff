# Mouse Without Borders receiver for Omarchy (optional)

We do not need to write a new receiver. One already exists and is open source:
[lucky-verma/mwb-linux](https://github.com/lucky-verma/mwb-linux) (MIT, Go, one binary).
It speaks the native **PowerToys** Mouse Without Borders protocol.

## Compatibility with the Windows host - read first

- **The hub PC currently runs the classic Microsoft Garage Mouse Without Borders 2.2.1.327, not PowerToys.** PowerToys is not installed.
- mwb-linux does **not** work with classic Garage MWB. Source check: it implements only the PowerToys crypto (PBKDF2-SHA512, fixed salt/IV at 50,000 iterations for old PowerToys, or random salt/IV at 100,000 iterations for PowerToys 0.101+). Classic Garage MWB uses PBKDF2-SHA1 with SHA-256 magic.
- Issue #2 on the mwb-linux repo is the same case: classic Garage 2.2.1.0327 -> `magic mismatch`. The author closed it and said to switch to PowerToys.
- **Primary input-sharing plan: Deskflow.** On Omarchy: `sudo pacman -S deskflow` (Arch `extra`, 1.27.0). On the Windows host: Deskflow server. See `INPUT-SHARING.md`.
- Use this folder only if the Windows host switches to **PowerToys MWB** (install PowerToys, quit the classic Garage MWB first because both use ports 15100-15101, enable Mouse Without Borders, set the security key). A second, experimental client (`NaveDanan/Mouse-Without-Borders-for-Linux`) claims classic Garage support, but targets GNOME/portal and is not tested on Omarchy.

## What it does (with PowerToys MWB on Windows)

- Receive-only mode injects input through Linux `uinput`. It does not need X11.
  That fits Omarchy (Arch + Hyprland / Wayland).
- One static binary (about 8 MB), no GUI dependencies.
- SHA-256 is checked before install.

Bidirectional mode needs X11 and is not for Wayland. Receive-only (Windows controls Linux) is what we want.

## Install (on Omarchy)

Copy this `mwb-omarchy` folder to the new system (it goes into `PC-Handoff` / the stick), then:

```bash
cd mwb-omarchy
sudo bash setup.sh
```

The script asks for:
- Windows host IP address (the Windows PC running PowerToys MWB).
- Security key: PowerToys -> Mouse Without Borders -> copy the key.
- Machine name (default `omarchy`).

It does:
1. Loads `uinput` at boot and lets users in the `input` group use `/dev/uinput`.
2. Adds a udev rule that keeps the virtual pointer at 1:1 speed.
3. Downloads `mwb-linux-amd64`, verifies its SHA-256, installs `/usr/local/bin/mwb`.
4. Writes `~/.config/mwb/config.toml` (mode 600) and disables clipboard sync.
5. Adds a systemd user service `mwb.service`.

Then:
1. Log out and back in (the `input` group change needs a new session).
2. `systemctl --user enable --now mwb.service`
   For the first test you can also run `mwb` in a terminal.
3. On Windows PowerToys: open Mouse Without Borders, click **Refresh connections**,
   drag `omarchy` next to the Windows machine in the layout. Keep
   **Move mouse relatively** OFF.
4. Move the Windows mouse over the shared edge into the Omarchy screen.

## Ports and firewall

- TCP 15101: control (handshake, mouse, keyboard).
- TCP 15100: clipboard and file channel (not used when `clipboard = false`).
- Allow only on your trusted LAN, not on the internet. Omarchy's firewall (UFW) is on by default; open them only when needed: `sudo ufw allow 15100:15101/tcp`.

## Notes

- `clipboard = false` in the config. On Hyprland, native Wayland apps do not use
  the X11 clipboard that mwb-linux bridges. Stop the service, set
  `clipboard = true`, install `xclip`, and restart if you want to try it.
- If the Windows PowerToys version is 0.100.2 or older, uncomment
  `legacy_crypto = true` in `config.toml`.
- If the config is empty (IP or key missing), edit `~/.config/mwb/config.toml`.
- To get the Windows IP: on Windows run `ipconfig`.
- This setup was checked for download and checksum only (v0.6.4, SHA-256
  `af7bc442c269430525b3958b19ca2ca96ea581defdb8e3ffbcd3e421db85d496`).
  It was not run on Omarchy here, and no PowerToys host was available.
