# POST-INSTALL - first steps after Omarchy boots

For `AW-AURORA-R13` ("3060 PC" / Tool Hub), Omarchy 4.6.1, full-disk LUKS install.

Open this file in Chromium on the fresh install (or on a phone):
https://github.com/Bindles/omarchy-handoff/blob/main/POST-INSTALL.md

Do the steps in order. Finish one step before you start the next one.

Checked against the Omarchy 4.6.1 source and manual (tag `v4.6.1`, Dec 10, 2026).

## 0. Before you start

- **Keep a USB keyboard plugged in** (wired or 2.4 GHz, not Bluetooth). The hub has no keyboard of its own, and the disk unlock screen needs typing.
- Your install password opens the encrypted disk, logs you in, and runs `sudo`. There is no recovery if you lose it.
- Terminal: `Super + Enter`. Menu: `Super + Space`. Network menu: `Super + Ctrl + N`. System menu: `Super + Esc`.

## 1. Network

- [ ] Plug in an Ethernet cable. It works with no setup (Killer E3100G, `r8169`).
- [ ] Wi-Fi (only if there is no cable): `Super + Ctrl + N`, pick your network, enter the password. `nmtui` in a terminal does the same.
- [ ] Test the connection:

  ```bash
  ping -c 3 archlinux.org
  ```

  Three replies = online.

## 2. First update

- [ ] Run `omarchy update` (same as `Super + Space` > Update > Omarchy).

  Do **not** run `sudo pacman -Syu`. Omarchy stops direct system upgrades on purpose: they skip the snapshot, migrations, and config updates. `omarchy update` takes a snapshot first, runs migrations, then upgrades. Where older notes (`HUB-HANDOFF.md`) say `sudo pacman -Syu`, use `omarchy update`.

- [ ] Type your password and wait. Reboot when it says to.
- [ ] Run `omarchy update` again after the reboot to confirm that nothing is left to update.

## 3. Secure Boot back on (optional)

Secure Boot is not needed for the hub. Turn it on if you want games that need it (for example Fortnite) or other Secure Boot-only features. Do this after the first update and reboot.

- [ ] Check the boot backend:

  ```bash
  omarchy boot backend
  ```

  It prints `systemd-boot`, `limine`, or `none`.

- [ ] **Easiest path: use the guided setup in the menu.** `Super + Space` > Setup > Security > Secure Boot. It walks through all the steps below and reopens by itself after each reboot.
  - If the menu has no Secure Boot item, Secure Boot is not available on this install.
  - If `omarchy boot backend` prints `limine`, you must use this menu path. It first moves the PC to systemd-boot. That takes two reboots, cannot be undone, and deletes older snapshots.
  - If it asks "BitLocker is suspended (or not used)?", answer Yes. Windows is gone from this PC.

- [ ] **Or do the same steps in a terminal:**
  1. `sudo omarchy boot secure --check`. If it prints nothing, the PC is ready. If it names a missing BIOS feature (TPM 2.0, IOMMU / Intel VT-d), turn it on in BIOS and run the check again. On this PC the Firmware TPM is already on.
  2. `systemctl reboot --firmware-setup` to reboot into BIOS.
  3. Clear all Secure Boot keys: **Security > Expert Key Management** > turn **Custom Mode** on > **Delete All Keys** > confirm > leave Custom Mode on > **Save & Exit** > Save Changes and Reset. (The Omarchy manual's Dell/Alienware row calls the path Boot Configuration > Secure Boot > Expert Key Management; on the R13 BIOS these items are under **Security**.) Do not pick "Reset All Keys" or "Restore Factory Keys".
  4. After the reboot, in Omarchy: `sudo omarchy boot secure enable`, then reboot.
  5. Most computers turn Secure Boot on by themselves after this. If this one does not: press F2 during boot > set **Secure Boot** to **Enabled**, save, reboot.
  6. Check: `sudo omarchy boot secure status`. Every line must say `PASS`.
- [ ] Trade-offs: hibernation does not work with Secure Boot on, and some old snapshots cannot be restored. Normal suspend works.

## 4. Restore from GitHub

Sources:

- `Bindles/omarchy-handoff` (public): these docs.
- `Bindles/wipe-backup-2026-12-15` (private): the pre-wipe backup, with `PROJECT-MAP.md`, docs, the Strata workspace, Tiny Iron design docs, and the encrypted secrets bundle.
- Code repos: `Bindles/rack-attack` (private), `Bindles/spaceclean`, `Bindles/fictory`.

- [ ] **Set up Git and sign in to GitHub:** `Super + Space` > Setup > Git (the same as `omarchy setup git`). Type your full name at `Full name>` and your email at `Email address>`, then answer **Yes** to "Sign in to GitHub?". Omarchy installs the GitHub CLI (`gh`), opens GitHub's new-token page with this computer's name, the scopes `repo`, `workflow`, `write:packages`, `read:org`, and no expiration already filled in, and waits for you to paste the token at `Token>`. Then check:

  ```bash
  gh auth status
  ```

  It must show the `Bindles` account.

- [ ] **Get this handoff repo:**

  ```bash
  gh repo clone Bindles/omarchy-handoff ~/handoff
  ```

  Read `~/handoff/README.md` next; it links the other docs.

- [ ] **Get the backup repo:**

  ```bash
  gh repo clone Bindles/wipe-backup-2026-12-15 ~/wipe-backup
  ```

  Read `~/wipe-backup/README.md` and `~/wipe-backup/PROJECT-MAP.md` before you restore anything. `PROJECT-MAP.md` lists every old project, its remote, its restore target, and known backup gaps.

- [ ] **Restore secrets** (SSH keys, `known_hosts`, old `.gitconfig`, Freebuff desktop state):

  ```bash
  cd ~/wipe-backup/secrets
  sha256sum -c SHA256SUMS
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 \
    -in secrets-2026-12-15.tar.gz.enc -out secrets.tar.gz \
    -pass pass:'PASTE_PASSPHRASE_HERE'
  tar -xzf secrets.tar.gz -C "$HOME" --strip-components=1
  chmod 700 "$HOME/.ssh"
  chmod 600 "$HOME/.ssh/id_ed25519" "$HOME/.ssh/wipe_backup_key" "$HOME/.ssh/rack_attack_key"
  rm secrets.tar.gz
  ```

  - The passphrase is **not** in any repo. It was sent in the Freebuff chat on Dec 15, 2026. Copy it to a password manager before you clear the chat.
  - This command puts the passphrase in your shell history. Clear that line after the restore, or use `-pass stdin` and paste the passphrase when asked.
  - This writes the old `.gitconfig` over the one from Setup > Git. Check `git config --global user.name` and `git config --global user.email`, and set them again if needed. If git complains about a Windows-only setting (for example a credential helper), remove that line.
  - The restored keys are deploy keys: `id_ed25519` for `fictory`, `wipe_backup_key` for the backup repo, `rack_attack_key` for `rack-attack`. `gh` uses its own token for cloning, so you do not need them for the steps below. Rotate them if you do not want to keep them, and delete the old deploy keys on GitHub (`gh repo deploy-key list --repo Bindles/<repo>`).
  - The bundle also writes the old Windows Freebuff desktop state files to `~/.config/freebuff-desktop/`. They are optional; keep them or ignore them.
  - **If you lost the passphrase:** skip this block. The other backup files are not locked, so restore everything else as below. Set your Git name and email again if they are missing. If you need an SSH key, make a new one with `ssh-keygen -t ed25519` and add the public key (`~/.ssh/id_ed25519.pub`) to GitHub.

- [ ] **Restore code repos** (the restore layout from `OMARCHY-PLAN.md`):

  ```bash
  mkdir -p ~/projects && cd ~/projects
  gh repo clone Bindles/rack-attack
  gh repo clone Bindles/spaceclean
  gh repo clone Bindles/fictory
  ```

  - Fictory docs: pull the saved branch (`cd ~/projects/fictory && git checkout docs/hotreload-handoff`) or copy them from the backup (`cp -a ~/wipe-backup/fictory-docs/. ~/projects/fictory/`). `iron-hotreload-performance-proposals.md` is only in the backup, not on the branch.
  - All other repos on the account: `gh repo list Bindles --limit 100`.

- [ ] **Restore notes and docs from the backup:**

  ```bash
  mkdir -p ~/Documents/Strata/Workspace
  cp -a ~/wipe-backup/strata-workspace/. ~/Documents/Strata/Workspace/
  ```

  - `~/wipe-backup/design/tiny-iron/`: start at `README.md`, then continue the plan from `KANBAN.md`.
  - `~/wipe-backup/space-scan/`: old PowerShell scripts and the disk report (Windows only); keep for reference.
  - Check the "backup gaps" in `PROJECT-MAP.md`: a project with no remote exists only if you have it in another backup.

- [ ] **Install fresh dependencies.** Do not copy build output. The backup has no `target/`, `node_modules/`, or similar. Install again in each repo, for example `cargo build` in `rack-attack`, and `npm install` in `~/Documents/Strata/Workspace/syntax-maps/`.
- [ ] **Check the result:**

  ```bash
  ls ~/handoff ~/wipe-backup ~/projects
  git -C ~/projects/rack-attack log -1 --oneline
  gh auth status
  ```

## 5. After this checklist (hub extras)

- [ ] **Passwordless Login** (so the hub can reboot with no keyboard): `Super + Space` > Setup > Security > Passwordless Login. Pick **Next boot**, **Next 3 boots**, or **Always**. It asks for your disk encryption password, then a confirmation ("This weakens disk encryption!"). Run the same menu item again to turn it off.
  - While it is on, the unlock key is inside the boot image and travels with the PC. Waking from sleep also stops asking for your password. Turning it off removes the key from the disk.
- [ ] **First-boot checks** (`HUB-HANDOFF.md`):

  ```bash
  lsblk -f            # only Linux partitions, LUKS on the 512 GB disk
  nvidia-smi          # RTX 3060
  nmcli device status
  ip -4 addr show
  ```

- [ ] **Input sharing:** read `~/handoff/HUB-HANDOFF.md` and `~/handoff/INPUT-SHARING.md`. Install Deskflow here (`omarchy pkg add deskflow`, or `sudo pacman -S deskflow`; `deskflow` is in the Arch `extra` repo) and Deskflow server on the Windows host. A USB keyboard and mouse work until then.
- [ ] **Bufferx:** join as `hub3060` with the coordinator URL and token from LEGIONPC. `wl-clipboard` is already installed. Copy the Linux `fbx` binary from LEGIONPC and run it; commands and details are in `HUB-HANDOFF.md`.
- [ ] **SSHD** (remote login): sshd is off by default and the firewall (UFW) is on by default. `Super + Space` > Setup > Security > SSHD asks "How would you like to add your SSH key?": pick **Grab key from GitHub** and type your GitHub username, or **Paste key manually** and paste a public key. After it has your key, it turns off password logins, starts the OpenSSH server, and opens port 22 (rate-limited).
- [ ] **Power:** in BIOS, set AC Power Recovery to **Power On**. Details are in `ENERGY-PLAN.md`.

## Notes on the older docs

- The USB stick was overwritten with the raw Omarchy 4.6.1 ISO, not Ventoy with `PC-Handoff/import.sh`. Restore comes from GitHub as in step 4, not from the stick.
- Where `HUB-HANDOFF.md` says `sudo pacman -Syu`, use `omarchy update`.
- Facts in this file were checked on Dec 15, 2026 against the Omarchy 4.6.1 manual and this PC's BIOS.
