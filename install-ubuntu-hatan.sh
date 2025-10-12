#!/bin/bash
# HATAN Ubuntu Auto Installer for Termux (Ubuntu Focal ARM64)
# Author: HATAN
# Version: 2.0

echo "======================================="
echo "     🚀 HATAN Ubuntu Auto Installer     "
echo "======================================="

# Step 1: Update Termux packages
echo "[*] Updating Termux packages..."
pkg update -y && pkg upgrade -y

# Step 2: Install essential packages
echo "[*] Installing essential packages..."
pkg install -y git python python2 php ruby perl nano bash curl wget openssl openssh clang nmap w3m dnsutils net-tools coreutils openjdk-17 proot termux-api

# Define paths
UBUNTU_DIR="$HOME/hatanbasic/termux-ubuntu"
HBASIC_SCRIPT="$HOME/hatanbasic/hatanbasic.py"
TARBALL="ubuntu.tar.gz"

# Step 3: Check Internet connection
echo "[*] Checking Internet connection..."
ping -c 1 google.com &>/dev/null || { echo "❌ No Internet! Please connect first."; exit 1; }

# Step 4: Clone termux-ubuntu repository if not found
echo "[*] Preparing directories..."
if [ -d "$UBUNTU_DIR" ]; then
    echo "[*] termux-ubuntu exists, skipping clone."
else
    mkdir -p "$HOME/hatanbasic"
    git clone https://github.com/Neo-Oli/termux-ubuntu.git "$UBUNTU_DIR"
fi

cd "$UBUNTU_DIR" || exit

# Step 5: Clean old images
echo "[*] Cleaning up old files..."
rm -rf ubuntu-fs "$TARBALL"

# Step 6: Download latest Ubuntu Focal ARM64 Base
DOWNLOAD_URL="https://cdimage.ubuntu.com/ubuntu-base/releases/20.04.5/release/ubuntu-base-20.04.5-base-arm64.tar.gz"
echo "[*] Downloading Ubuntu Focal ARM64..."
wget -O "$TARBALL" "$DOWNLOAD_URL"

if [ $? -ne 0 ]; then
    echo "❌ ERROR: Download failed. Check the URL or your connection."
    exit 1
fi

# Step 7: Extract Ubuntu filesystem
mkdir -p ubuntu-fs
echo "[*] Extracting Ubuntu image..."
proot --link2symlink tar -xf "$TARBALL" -C ubuntu-fs --exclude='dev'

if [ $? -ne 0 ]; then
    echo "❌ ERROR: Extraction failed. The file may be corrupt."
    rm -f "$TARBALL"
    exit 1
fi

echo "nameserver 1.1.1.1" > ubuntu-fs/etc/resolv.conf

# Step 8: Create start script
BIN="start-ubuntu.sh"
echo "[*] Creating start script..."
cat > "$BIN" <<- EOM
#!/bin/bash
cd \$(dirname \$0)
unset LD_PRELOAD
command="proot"
command+=" --link2symlink -0 -r ubuntu-fs"
command+=" -b /dev -b /proc -b /etc/resolv.conf"
command+=" -w /root"
command+=" /usr/bin/env -i HOME=/root PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin TERM=\$TERM LANG=C.UTF-8 /bin/bash --login"
if [ -n "\$1" ]; then
    \$command -c "\$@"
else
    exec \$command
fi
EOM

chmod +x "$BIN"
echo "[✔] Start script created: ./$BIN"

# Step 9: Add alias for easier launch
if ! grep -q "alias ubuntu=" "$HOME/.bashrc"; then
    echo "alias ubuntu='cd $UBUNTU_DIR && ./start-ubuntu.sh'" >> "$HOME/.bashrc"
    echo "[✔] Added alias: type 'ubuntu' to start Ubuntu anytime."
fi

# Step 10: Copy HATAN BASIC script if available
echo "[*] Copying HATAN BASIC script..."
if [ -f "$HBASIC_SCRIPT" ]; then
    cp "$HBASIC_SCRIPT" "$UBUNTU_DIR/ubuntu-fs/root/hatanbasic.py"
    echo "[✔] hatanbasic.py copied successfully."
    AUTO_RUN=true
else
    echo "⚠️ Warning: hatanbasic.py not found, skipping auto-run."
    AUTO_RUN=false
fi

# Step 11: Launch Ubuntu and run setup
echo "[✔] Ubuntu installation complete!"
echo "[*] Launching Ubuntu environment..."

if [ "$AUTO_RUN" = true ]; then
./start-ubuntu.sh <<'EOF'
apt update -y
dpkg -s python3 &>/dev/null || apt install -y python3

if [ -f "/root/hatanbasic.py" ]; then
    echo "[*] Running hatanbasic.py..."
    python3 /root/hatanbasic.py
else
    echo "Error: hatanbasic.py not found inside Ubuntu."
fi
EOF
else
    ./start-ubuntu.sh
fi
