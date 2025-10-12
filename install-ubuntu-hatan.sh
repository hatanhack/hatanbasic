#!/bin/bash
# HATAN Ubuntu Auto Installer for Termux (Ubuntu Focal ARM64)
# Author: HATAN
# Version: 2.1 (Ubuntu-ready)

echo "======================================="
echo "     🚀 HATAN Ubuntu Auto Installer     "
echo "======================================="

# Step 1: Prepare directories and clone termux-ubuntu
UBUNTU_DIR="$HOME/hatanbasic/termux-ubuntu"
HBASIC_SCRIPT="$HOME/hatanbasic/hatanbasic.py"
TARBALL="ubuntu.tar.gz"

mkdir -p "$HOME/hatanbasic"
if [ ! -d "$UBUNTU_DIR" ]; then
    git clone https://github.com/Neo-Oli/termux-ubuntu.git "$UBUNTU_DIR"
fi

cd "$UBUNTU_DIR" || exit

# Step 2: Clean old images
rm -rf ubuntu-fs "$TARBALL"

# Step 3: Download Ubuntu
DOWNLOAD_URL="https://cdimage.ubuntu.com/ubuntu-base/releases/20.04.5/release/ubuntu-base-20.04.5-base-arm64.tar.gz"
wget -O "$TARBALL" "$DOWNLOAD_URL" || { echo "❌ Download failed"; exit 1; }

# Step 4: Extract Ubuntu
mkdir -p ubuntu-fs
proot --link2symlink tar -xf "$TARBALL" -C ubuntu-fs --exclude='dev'
echo "nameserver 1.1.1.1" > ubuntu-fs/etc/resolv.conf

# Step 5: Create start script
BIN="start-ubuntu.sh"
cat > "$BIN" <<- EOM
#!/bin/bash
cd \$(dirname \$0)
unset LD_PRELOAD
command="proot --link2symlink -0 -r ubuntu-fs -b /dev -b /proc -b /etc/resolv.conf -w /root /usr/bin/env -i HOME=/root PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin TERM=\$TERM LANG=C.UTF-8 /bin/bash --login"
if [ -n "\$1" ]; then
    \$command -c "\$@"
else
    exec \$command
fi
EOM
chmod +x "$BIN"

# Step 6: Add alias
if ! grep -q "alias ubuntu=" "$HOME/.bashrc"; then
    echo "alias ubuntu='cd $UBUNTU_DIR && ./start-ubuntu.sh'" >> "$HOME/.bashrc"
fi

# Step 7: Copy HATAN BASIC script
AUTO_RUN=false
if [ -f "$HBASIC_SCRIPT" ]; then
    cp "$HBASIC_SCRIPT" "$UBUNTU_DIR/ubuntu-fs/root/hatanbasic.py"
    AUTO_RUN=true
fi

# Step 8: Launch Ubuntu and install packages
./start-ubuntu.sh <<'EOF'
apt update -y && apt upgrade -y
dpkg -s python3 &>/dev/null || apt install -y python3 git curl wget nano
if [ -f "/root/hatanbasic.py" ]; then
    python3 /root/hatanbasic.py
fi
EOF
