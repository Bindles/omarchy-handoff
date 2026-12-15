#!/usr/bin/env bash
# Mouse Without Borders receiver for Omarchy (Arch Linux + Hyprland/Wayland).
# Installs the open-source mwb-linux client in receive-only mode.
# Requires PowerToys Mouse Without Borders on the Windows host (>= 0.101 default; <= 0.100.2 legacy_crypto).
# It does NOT work with the classic Microsoft Garage Mouse Without Borders 2.2.1 app.
# Source: https://github.com/lucky-verma/mwb-linux (MIT)
#
# Usage:
#   sudo bash setup.sh
# Optional env vars: MWB_HOST=<windows ip> MWB_KEY=<security key> MWB_NAME=omarchy

set -euo pipefail

REPO="lucky-verma/mwb-linux"
BIN_PATH="/usr/local/bin/mwb"
SERVICE_NAME="mwb.service"

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0" >&2
  exit 1
fi

TARGET_USER="${SUDO_USER:-}"
if [ -z "$TARGET_USER" ] || [ "$TARGET_USER" = "root" ]; then
  echo "Run this as your normal user: sudo bash $0" >&2
  exit 1
fi
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
if [ -z "$TARGET_HOME" ] || [ ! -d "$TARGET_HOME" ]; then
  echo "Cannot find home directory for $TARGET_USER" >&2
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  echo "This script is for Omarchy / Arch Linux (pacman not found)." >&2
  exit 1
fi

case "$(uname -m)" in
  x86_64|amd64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
ASSET="mwb-linux-${ARCH}"

# --- 1. uinput permissions -------------------------------------------------
echo "[1/5] Input permissions (uinput)..."
modprobe uinput
printf 'uinput\n' > /etc/modules-load.d/uinput.conf
cat > /etc/udev/rules.d/99-mwb-uinput.rules <<'EOF'
KERNEL=="uinput", GROUP="input", MODE="0660"
EOF
cat > /etc/udev/rules.d/99-mwb-libinput.rules <<'EOF'
# Keep the virtual pointer 1:1 (no pointer acceleration).
ACTION=="add|change", SUBSYSTEM=="input", ATTRS{name}=="mwb-mouse", ENV{LIBINPUT_ACCEL_PROFILE}="flat", ENV{LIBINPUT_ACCEL_SPEED}="0"
EOF
udevadm control --reload-rules
udevadm trigger --name-match=uinput >/dev/null 2>&1 || true
usermod -aG input "$TARGET_USER"

# --- 2. Download and verify the single binary ------------------------------
echo "[2/5] Downloading mwb-linux ($ASSET)..."
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
curl -fsSL "https://github.com/${REPO}/releases/latest/download/${ASSET}" -o "$TMP_DIR/$ASSET"
curl -fsSL "https://github.com/${REPO}/releases/latest/download/checksums.txt" -o "$TMP_DIR/checksums.txt"
EXPECTED="$(awk -v f="$ASSET" '$2 == f {print $1}' "$TMP_DIR/checksums.txt" | head -n1)"
ACTUAL="$(sha256sum "$TMP_DIR/$ASSET" | awk '{print $1}')"
if [ -z "$EXPECTED" ] || [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "Checksum check failed. Aborting." >&2
  exit 1
fi
install -D -m 755 "$TMP_DIR/$ASSET" "$BIN_PATH"
echo "  Installed $BIN_PATH"

# --- 3. Config -------------------------------------------------------------
echo "[3/5] Config..."
CONFIG_DIR="$TARGET_HOME/.config/mwb"
CONFIG_FILE="$CONFIG_DIR/config.toml"
toml_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

if [ -f "$CONFIG_FILE" ]; then
  echo "  Keeping existing $CONFIG_FILE"
  SHOW_NAME="$(sed -n 's/^name *= *"\(.*\)"/\1/p' "$CONFIG_FILE" | head -n1)"
  SHOW_NAME="${SHOW_NAME:-omarchy}"
else
  WIN_HOST="${MWB_HOST:-}"
  WIN_KEY="${MWB_KEY:-}"
  WIN_NAME="${MWB_NAME:-omarchy}"
  if [ -t 0 ]; then
    if [ -z "$WIN_HOST" ]; then
      read -r -p "Windows host IP address: " WIN_HOST || true
    fi
    if [ -z "$WIN_KEY" ]; then
      read -r -p "Security key (PowerToys > Mouse Without Borders): " WIN_KEY || true
    fi
  fi
  SHOW_NAME="${WIN_NAME}"
  mkdir -p "$CONFIG_DIR"
  cat > "$CONFIG_FILE" <<EOF
# MWB Linux config. This file holds the shared security key: keep it private.
host = "$(toml_escape "$WIN_HOST")"
key = "$(toml_escape "$WIN_KEY")"
name = "$(toml_escape "$WIN_NAME")"
clipboard = false
# legacy_crypto = true   # uncomment if Windows PowerToys is 0.100.2 or older
EOF
  chown -R "$TARGET_USER:$TARGET_USER" "$CONFIG_DIR"
  chmod 700 "$CONFIG_DIR"
  chmod 600 "$CONFIG_FILE"
  if [ -z "$WIN_HOST" ] || [ -z "$WIN_KEY" ]; then
    echo "  NOTE: host or key is empty. Edit $CONFIG_FILE before starting."
  fi
fi

# --- 4. Systemd user service ----------------------------------------------
echo "[4/5] Systemd user service..."
UNIT_DIR="$TARGET_HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"
cat > "$UNIT_DIR/$SERVICE_NAME" <<EOF
[Unit]
Description=Mouse Without Borders receiver (mwb-linux)
After=graphical-session.target network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=$BIN_PATH
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
EOF
chown "$TARGET_USER:$TARGET_USER" "$UNIT_DIR/$SERVICE_NAME"

# --- 5. Done ---------------------------------------------------------------
echo "[5/5] Done."
cat <<EOF

Next steps:
  1. Log out and back in (so the new input group applies).
  2. Start the receiver:
       systemctl --user enable --now $SERVICE_NAME
     Or run it once in a terminal:  mwb
  3. In Windows PowerToys > Mouse Without Borders:
     - Use the same security key.
     - Click "Refresh connections".
     - Place "$SHOW_NAME" next to the Windows PC in the device layout.
  4. Move the Windows cursor over the shared edge.

Firewall: allow TCP 15100-15101 on the trusted LAN only.
Security: the Windows host can control this PC's keyboard and mouse.
Use it only on a network you trust.
EOF
