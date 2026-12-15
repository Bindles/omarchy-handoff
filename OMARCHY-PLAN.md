# Plan: Windows to Omarchy on Alienware Aurora

This is the PC `AW-AURORA-R13` ("3060 PC" / Tool Hub). See `HUB-HANDOFF.md` for the hub role, input sharing and first-boot checks.
The handoff lives at https://github.com/Bindles/omarchy-handoff (public).

Status (Dec 15, 2026): the backup is on GitHub, and the USB stick holds the raw Omarchy 4.6.1 ISO (not Ventoy). **The Ventoy stick backup and the `PC-Handoff`/`map.json`/`import.sh` stick restore are replaced by the GitHub restore.** After the wipe, follow [POST-INSTALL.md](POST-INSTALL.md). Use `omarchy update`, not `sudo pacman -Syu`.

## 1. The short version

You do not want the models anymore. So the simplest route is a **full-disk wipe install**.

1. Back up code, notes, configs, SSH keys and gitconfig to GitHub: `Bindles/wipe-backup-2026-12-15` (private) and the handoff docs in `Bindles/omarchy-handoff` (public).
2. Write the raw Omarchy 4.6.1 ISO to the USB stick (not Ventoy). Boot it and run the Omarchy **full-disk wipe** install.
3. Boot Omarchy. Connect Ethernet. Follow [POST-INSTALL.md](POST-INSTALL.md): run `omarchy update`, then restore from GitHub (`~/handoff`, `~/wipe-backup`, code in `~/projects`, secrets to `~/.ssh` and `~/.gitconfig`).
4. Done. The whole disk is Omarchy. No Windows, no recovery partitions, no extra step.

Why this is the simplest option:
- Models: not kept. They go with the wipe. No copy, no download, no rebuild.
- No BitLocker change. No shrink. No dual boot. No partition cleanup at the end.
- The full wipe removes the Dell recovery partitions itself.
- You have an Ethernet cord, so network after install is safe.
- One loss: Windows is gone as a fallback. So the backup must be checked before the wipe.

## 2. Current facts (checked)

### Disk 0: NVMe PM9A1 512GB (476.9 GiB), GPT, the only internal disk
| Part | Type | Size | What | After full wipe |
| --- | --- | --- | --- | --- |
| 1 | System | 0.2 GiB | Windows EFI | gone |
| 2 | Reserved | 0.12 GiB | MSR | gone |
| 3 | Basic | 456.12 GiB | C: NTFS "OS", 239.6 GiB free | gone |
| 4 | Recovery | 1.01 GiB | WINRETOOLS | gone |
| 5 | Recovery | 18.05 GiB | Image (Dell factory reset) | gone |
| 6 | Recovery | 1.43 GiB | DELLSUPPORT | gone |

Health: `Healthy`, `OK`. All 476.9 GiB becomes Omarchy.

### Disk 1: USB stick D: "EMTEC C410", 28.8 GiB
- It held `autorun.inf`, `EMTEC.ico`, `EMTEC.icns` (EMTEC ads) and `not_distro\`. `not_distro` is copied elsewhere, so the stick could be erased.
- FAT32 could not hold the 5.99 GiB ISO ("File Too Large").
- The stick now holds the raw Omarchy 4.6.1 ISO, written directly (not Ventoy). It holds no backup files; the backup is on GitHub.

### Omarchy ISO
`C:\Users\B1NDL\Downloads\omarchy-4.6.1-x86.iso` (5.99 GiB).
SHA-256: `9421056D1963885737E2748CCD8E4C64776A04C335588C8DD70C97B621D4A594`

### BitLocker
C: is `FullyEncrypted`, protection `On` (checked 2026-12-15 with admin).
This does not block a full-disk wipe. No need to turn it off or wait for decryption.
(It only mattered when Linux had to read C:.)

### Models
About 52.7 GiB (Qwen4-ISTA, prepared, packs, mmproj).
Not kept. They are deleted with the wipe. No backup, no re-download.

### Network
Ethernet cord available. Expected to work in Omarchy after install.

## 3. Chosen setup
- Backup scope: code + docs + configs. Also SSH key pair, `known_hosts` and `.gitconfig`.
- Not in backup: models, `not_distro`, the Strata app, Downloads, installers, browser data, build output (`target/`).
- Backup form (replaced the stick plan): GitHub. `Bindles/wipe-backup-2026-12-15` (private) holds `PROJECT-MAP.md`, docs, the Strata workspace, Tiny Iron design docs, and the encrypted secrets bundle (`secrets/`). `Bindles/omarchy-handoff` (public) holds the handoff docs.
- Restore layout (used by [POST-INSTALL.md](POST-INSTALL.md) step 4): handoff to `~/handoff`; backup repo to `~/wipe-backup`; repos and projects to `~/projects/<name>`; SSH to `~/.ssh`; git identity to `~/.gitconfig`; Strata workspace back to `~/Documents/Strata/Workspace`.
- Non-git projects and notes: they are in `~/wipe-backup`; restore targets are in `~/wipe-backup/PROJECT-MAP.md`.
- Stick: raw `omarchy-4.6.1-x86.iso`, written directly (not Ventoy). It holds no backup files.
- Install: Omarchy **full-disk wipe**. Windows and all recovery partitions are deleted by the installer. Omarchy 4.6+ always encrypts the disk (LUKS). The hub has no keyboard at boot: plug in a USB keyboard for install and first boot, then enable Setup > Security > Passwordless Login for unattended reboots (see HUB-HANDOFF.md).
- Update: `omarchy update` (or `Super + Space` > Update > Omarchy), not `sudo pacman -Syu`. Omarchy blocks direct system upgrades.

## 4. Phase 0 - Back up (REPLACED by the GitHub backup)

**Replaced (Dec 15, 2026).** The Ventoy stick backup plan (`C:\PC-Handoff\`, `map.json`, `import.sh`, `CHECKSUMS.sha256`) is not used. Do not run those steps. The backup was pushed to GitHub instead:

- `Bindles/wipe-backup-2026-12-15` (private): `PROJECT-MAP.md`, `fictory-docs/`, `strata-workspace/`, `space-scan/`, `design/tiny-iron/`, and `secrets/` (encrypted bundle + restore notes).
- `Bindles/omarchy-handoff` (public): these handoff docs, including [POST-INSTALL.md](POST-INSTALL.md).
- Other git repos: `Bindles/rack-attack` (private), `Bindles/spaceclean`, and `Bindles/fictory` (docs branch `docs/hotreload-handoff`).

The stick was written with the raw ISO, not Ventoy. The backup scope and restore layout in section 3 still apply.

## 5. Phase 1 - Install Omarchy (full disk wipe)
Point of no return: this deletes Windows, the models and all Dell recovery partitions.

1. Plug in the stick. Press F12. Pick the USB stick.
2. Boot the stick directly (it holds the raw ISO; there is no Ventoy menu).
3. Start the Omarchy installer. On this PC there is one internal disk, so the disk-select screen is skipped. Pick **Full disk install** (not "Free space").
   Check the summary: partitions 1-6 above all go.
4. Disk encryption: Omarchy always installs with LUKS encryption; there is no skip option (Ctrl+C aborts). Set the user/drive password and write it down (no recovery if lost). A USB keyboard must be plugged in for the installer and first boot. After first boot, enable Setup > Security > Passwordless Login so the hub can reboot unattended, and test one reboot.
5. Wait for install. Reboot. Remove the stick.
6. Check: Ethernet works, audio, GPU drivers, keyboard.
7. Follow [POST-INSTALL.md](POST-INSTALL.md) next: network, `omarchy update`, Secure Boot (optional), restore from GitHub.

Checkpoint B: Omarchy boots and gets online over Ethernet.

## 6. Phase 2 - Restore your work (REPLACED by the GitHub restore)

**Replaced (Dec 15, 2026).** Do not use a stick or `import.sh`. Follow [POST-INSTALL.md](POST-INSTALL.md) step 4:

1. Set up Git and sign in to GitHub (`Super + Space` > Setup > Git, or `omarchy setup git`).
2. Clone the handoff repo to `~/handoff`: `gh repo clone Bindles/omarchy-handoff ~/handoff`.
3. Clone the backup repo to `~/wipe-backup`: `gh repo clone Bindles/wipe-backup-2026-12-15 ~/wipe-backup`.
4. Restore secrets with `~/wipe-backup/secrets/README.md` (the passphrase is not in any repo). Skip this if you do not have the passphrase; set your git name/email again or make a new SSH key.
5. Clone code repos into `~/projects`: `rack-attack`, `spaceclean`, `fictory`. Read `~/wipe-backup/PROJECT-MAP.md` for restore targets and backup gaps.
6. Copy `strata-workspace/*` to `~/Documents/Strata/Workspace`, and get the fictory docs from the `docs/hotreload-handoff` branch or `fictory-docs/*` in the backup.

The old plan (run `PC-Handoff/import.sh` from the Ventoy data volume, then copy `handoff\` from the stick) is replaced by the steps above.

Checkpoint C: all projects and configs back from GitHub. Done.

## 7. Fallback
- Before the install: Windows is intact. If the GitHub backup is missing anything, fix and redo.
- After the install starts: Windows is gone. If Omarchy fails, reinstall from the USB stick (it holds the raw Omarchy 4.6.1 ISO). The handoff repo is at https://github.com/Bindles/omarchy-handoff; the backup is at https://github.com/Bindles/wipe-backup-2026-12-15.
- If the stick dies: write the Omarchy 4.6.1 ISO to it again (download it from omarchy.org if the local copy is gone). Code and configs restore from GitHub. Re-make the SSH key if you do not have the secrets passphrase.

## 8. Readiness checklist (before the install)

You confirm (answer yes/no):
1. You do not need the models, Windows, the Strata app, Downloads, browser data or anything else on the disk. Only the backup is kept.
   List anything else you need kept, or say "nothing else".
2. `not_distro` is safe elsewhere. The stick can be erased. (Already said yes.)
3. OK that the installer wipes the whole disk: Windows and all Dell recovery partitions are gone for good, and there is no Windows fallback.
4. The PC has Ethernet in Omarchy, and the GitHub account `Bindles` is ready.
5. No one else uses this PC during the work. Do not power off or pull the stick while it runs.
6. OK to write the raw Omarchy 4.6.1 ISO to the stick (not Ventoy), and to put code in `~/projects`.
7. A USB keyboard (wired or 2.4 GHz) can be plugged in for the install and first boot. OK to turn on Passwordless Login after first boot so the hub reboots without typing the disk password? (It keeps a key in the boot image; turn off when not needed.)

Hard checks:
- Disk 0 health: `Healthy` / `OK`. (done)
- ISO SHA-256 recorded. (done)
- BitLocker: no action needed for a full wipe. (done)
- Backup pushed to GitHub (`Bindles/wipe-backup-2026-12-15`); USB stick written with the ISO and verified. (done)
