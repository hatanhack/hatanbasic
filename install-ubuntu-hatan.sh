cat > install-ubuntu-hatan.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

LOGFILE="$HOME/hatan_install.log"
exec > >(tee -a "$LOGFILE") 2>&1

echo "== HATAN BASIC Ubuntu installer =="

if [[ -z "$PREFIX" ]]; then
  echo "This script expects to run inside Termux." >&2
fi

echo "Checking for basic packages..."
pkg update -y || true
pkg install -y proot proot-distro wget tar curl git python openssh || true

if command -v proot-distro >/dev/null 2>&1; then
  echo "Using proot-distro to install Ubuntu (recommended)."
  if proot-distro list | grep -qi ubuntu; then
    echo "Ubuntu already installed, removing old version..."
    proot-distro remove ubuntu || true
  fi
  proot-distro install ubuntu-22.04 || true
  echo "Launching Ubuntu and running hatanbasic.py inside it."
  proot-distro login ubuntu -- /bin/bash -c "cd /root || true; if [ -f /root/hatanbasic/hatanbasic.py ]; then python3 /root/hatanbasic/hatanbasic.py; else git clone https://github.com/hatanhack/hatanbasic.git /root/hatanbasic && python3 /root/hatanbasic/hatanbasic.py; fi"
  exit 0
fi

UBUNTU_DIR="$HOME/ubuntu-hatan"
ROOTFS_URL="https://raw.githubusercontent.com/Neo-Oli/termux-ubuntu/master/ubuntu.sh"

mkdir -p "$UBUNTU_DIR"
cd "$UBUNTU_DIR"

if [ ! -f install-ubuntu-neo-oli.sh ]; then
  echo "Downloading Neo-Oli installer..."
  wget -q -O install-ubuntu-neo-oli.sh "$ROOTFS_URL"
  chmod +x install-ubuntu-neo-oli.sh
fi

./install-ubuntu-neo-oli.sh || true

if [ -f "$UBUNTU_DIR/start-ubuntu.sh" ]; then
  bash "$UBUNTU_DIR/start-ubuntu.sh" -c "cd /root || true; if [ -d /root/hatanbasic ]; then cd /root/hatanbasic && python3 hatanbasic.py; else git clone https://github.com/hatanhack/hatanbasic.git /root/hatanbasic && python3 /root/hatanbasic/hatanbasic.py; fi"
else
  echo "Could not find start script; please inspect $UBUNTU_DIR" >&2
fi
EOF
