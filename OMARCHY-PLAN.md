# Plan: Windows to Omarchy on Alienware Aurora

This is the PC `AW-AURORA-R13` ("3060 PC" / Tool Hub). See `HUB-HANDOFF.md` for the hub role, input sharing and first-boot checks.
The handoff lives at https://github.com/Bindles/omarchy-handoff (public).

Status: DRAFT for review. No destructive step has run. No backup file is made yet.

## 1. The short version

You do not want the models anymore. So the simplest route is a **full-disk wipe install**.

1. Back up code, notes, configs, SSH key and gitconfig from Windows to the USB stick.
   Put the Omarchy ISO on the same stick (Ventoy on exFAT).
2. Boot the stick and run the Omarchy **full-disk wipe** install.
   This deletes Windows, the models and all Dell recovery partitions in one step.
3. Boot Omarchy. Connect Ethernet. Run `import.sh` from the stick.
   Code and configs come back to `~/projects`, `~/.ssh` and `~/.gitconfig`.
4. Done. The whole disk is Omarchy. No Windows, no recovery partitions, no extra step.

Why this is the simplest option:
- Models: not kept. They go with the wipe. No copy, no download, no rebuild.
- No BitLocker change. No shrink. No dual boot. No partition cleanup at the end.
- The full wipe removes the Dell recovery partitions itself.
- You have an Ethernet cord, so network after install is safe.
- Backup is small (about 650 MB). It fits on the stick with the 5.99 GiB ISO.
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

### Disk 1: USB stick D: "EMTEC C410", 28.8 GiB, MBR, FAT32, 19.4 GiB free
- Contains `autorun.inf`, `EMTEC.ico`, `EMTEC.icns` (EMTEC ads) and `not_distro\`.
- `not_distro` is already copied elsewhere. The stick can be erased.
- FAT32 cannot hold one file over 4 GiB. The ISO is 5.99 GiB. That was the "File Too Large" error.
- Ventoy on exFAT fixes that: no file-size limit, and one stick holds ISO + backup.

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
- Backup form: `map.json` + `MAP.md` + one `import.sh`, plus `CHECKSUMS.sha256`.
- Restore layout: repos and projects to `~/projects/<name>`; SSH to `~/.ssh`; git identity to `~/.gitconfig`.
- Non-git projects: copy the files. Suggest a repo name and a `.gitignore` in the map. `git init` when you are ready.
- Stick: Ventoy on exFAT, holding `omarchy-4.6.1-x86.iso` and `PC-Handoff\`.
- Install: Omarchy **full-disk wipe**. Windows and all recovery partitions are deleted by the installer. Omarchy 4.6+ always encrypts the disk (LUKS). The hub has no keyboard at boot: plug in a USB keyboard for install and first boot, then enable Setup > Security > Passwordless Login for unattended reboots (see HUB-HANDOFF.md).
- Push to GitHub: optional. The backup works without it. `import.sh` clones pushed repos and copies stick-only repos.

## 4. Phase 0 - Back up (Windows; nothing destroyed yet)
1. Build `C:\PC-Handoff\`:
   - `MAP.md`, `map.json` (what each project is, where it came from, where it goes).
   - `projects\` full copies of non-git projects: `spaceclean`, `keyless`, `Workspace` scripts/notes, `space scan` scripts, `Strata\Precise` notes.
   - `projects\` full copies of git repos with local-only work or no remote: `fictory` (incl. 5 untracked files), `rack-attack` (no remote).
   - `configs\` + `secrets\`: `id_ed25519`, `id_ed25519.pub`, `known_hosts`, `.gitconfig`.
   - `docs\` notes not in a project.
   - `import.sh`.
   - `handoff\`: a full copy of the GitHub handoff repo (README.md, HUB-HANDOFF.md, INPUT-SHARING.md, ENERGY-PLAN.md, OMARCHY-PLAN.md, mwb-omarchy\) so every link works offline. The repo is https://github.com/Bindles/omarchy-handoff.
   - `CHECKSUMS.sha256` (SHA-256 of every file).
2. Optional: push `fictory` and make GitHub repos for the non-git projects. Not needed for the backup to work.
3. Make the stick: install Ventoy on D: (exFAT). This erases the stick; that is fine.
4. Copy `omarchy-4.6.1-x86.iso` and `PC-Handoff\` to the stick. Check the SHA-256 of the ISO and the backup on the stick.
5. Test only: boot the stick to the Ventoy menu (F12 on Dell/Alienware). Do not start the installer. Power off.

Checkpoint A: backup on the stick and checked; ISO on the stick and checked; stick boots to the Ventoy menu. Windows is still intact.

## 5. Phase 1 - Install Omarchy (full disk wipe)
Point of no return: this deletes Windows, the models and all Dell recovery partitions.

1. Plug in the stick. Press F12. Pick the USB stick.
2. Ventoy menu -> `omarchy-4.6.1-x86.iso`.
3. Start the Omarchy installer. Pick disk 0 (PM9A1, 512GB).
4. Pick the option that **wipes the whole disk** (all partitions).
   Check the summary: partitions 1-6 above all go.
5. Disk encryption: Omarchy always installs with LUKS encryption; there is no skip option (Ctrl+C aborts). Set the user/drive password and write it down (no recovery if lost). A USB keyboard must be plugged in for the installer and first boot. After first boot, enable Setup > Security > Passwordless Login so the hub can reboot unattended, and test one reboot.
6. Wait for install. Reboot. Remove the stick.
7. Check: Ethernet works, audio, GPU drivers, keyboard.

Checkpoint B: Omarchy boots and gets online over Ethernet.

## 6. Phase 2 - Restore your work
1. Plug in the stick. Mount the Ventoy data volume (exFAT).
2. Run `bash /path/to/stick/PC-Handoff/import.sh` (exact path is in `MAP.md`).
   It clones pushed repos, copies stick-only repos/files to `~/projects`, restores `~/.ssh` (600/644) and `~/.gitconfig`.
3. Test: `ssh -T git@github.com`. Check `map.json`: every project is in `~/projects`. Check one repo builds.
4. Put this handoff on disk: `git clone https://github.com/Bindles/omarchy-handoff ~/handoff` (or copy `handoff\` from the stick). A new agent should start at `~/handoff/README.md`.
5. Unplug the stick.

Checkpoint C: all projects and configs back. Done.

## 7. Fallback
- Before Phase 1: Windows is intact. If backup fails, fix and redo.
- After Phase 1 starts: Windows is gone. If Omarchy fails, reinstall from the stick (Ventoy still holds ISO + backup). The handoff repo is at https://github.com/Bindles/omarchy-handoff.
- If the stick dies: clone pushed repos from GitHub. Re-make the SSH key and add it to GitHub. Local-only repos would be lost, so the stick backup should be copied to a second place if you care.

## 8. Readiness checklist - nothing starts until this is done

You confirm (answer yes/no):
1. You do not need the models, Windows, the Strata app, Downloads, browser data or anything else on the disk. Only the backup in this plan is kept.
   List anything else you need kept, or say "nothing else".
2. `not_distro` is safe elsewhere. The stick can be erased. (Already said yes.)
3. OK that the installer wipes the whole disk: Windows and all Dell recovery partitions are gone for good, and there is no Windows fallback.
4. The PC has Ethernet in Omarchy, and the GitHub account `Bindles` is ready.
5. No one else uses this PC during the work. Do not power off or pull the stick while it runs.
6. OK to use Ventoy + exFAT for the stick, and to put code in `~/projects`.
7. A USB keyboard (wired or 2.4 GHz) can be plugged in for the install and first boot. OK to turn on Passwordless Login after first boot so the hub reboots without typing the disk password? (It keeps a key in the boot image; turn off when not needed.)

Hard checks:
- Disk 0 health: `Healthy` / `OK`. (done)
- ISO SHA-256 recorded. (done)
- BitLocker: no action needed for a full wipe. (done)
- Backup checksums on the stick and Ventoy boot test: done in Phase 0.

When all items are yes, say "go" and Phase 0 starts.
