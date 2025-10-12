#!/bin/bash
# HATAN BASIC Auto Installer + Ubuntu Focal ARM64 for Termux

# Step 1: Update Termux packages
echo "[*] Updating Termux packages..."
pkg update -y && pkg upgrade -y

# Step 2: Install essential packages
echo "[*] Installing essential packages..."
pkg install -y git python python2 php ruby perl nano bash curl wget openssl openssh clang nmap w3m dnsutils net-tools coreutils openjdk-17 proot termux-api

# Define paths (Corrected HBASIC_SCRIPT path)
UBUNTU_DIR="$HOME/hatanbasic/termux-ubuntu"
HBASIC_SCRIPT="$HOME/hatanbasic/hatanbasic.py"

# Step 3: Clone termux-ubuntu repository if it doesn't exist
echo "[*] Cloning termux-ubuntu repository..."
if [ -d "$UBUNTU_DIR" ]; then
    echo "[*] termux-ubuntu exists, skipping clone."
else
    mkdir -p "$HOME/hatanbasic"
    git clone https://github.com/Neo-Oli/termux-ubuntu.git "$UBUNTU_DIR"
fi

cd "$UBUNTU_DIR"

# Step 4: Remove any old Ubuntu images
echo "[*] Cleaning up old images and files..."
rm -rf ubuntu-fs ubuntu.tar.gz

# Step 5: Download Ubuntu Focal ARM64 (UPDATED URL)
TARBALL="ubuntu.tar.gz"
# This URL is more stable and provides the necessary base files.
DOWNLOAD_URL="https://cloud-images.ubuntu.com/focal/current/focal-server-cloudimg-arm64-wsl.root.tar.gz"
echo "[*] Downloading Ubuntu Focal ARM64 from stable source..."
wget -O "$TARBALL" "$DOWNLOAD_URL"

# Check if download succeeded
if [ $? -ne 0 ]; then
    echo "❌ ERROR: Download failed. The URL may be dead: $DOWNLOAD_URL"
    exit 1
fi

# Step 6: Extract Ubuntu
mkdir -p ubuntu-fs
echo "[*] Extracting Ubuntu image..."
proot --link2symlink tar -xf "$TARBALL" -C ubuntu-fs --exclude='dev'

# Check if extraction succeeded
if [ $? -ne 0 ]; then
    echo "❌ ERROR: Extraction failed. The downloaded file might be corrupt. Deleting it now."
    rm -f "$TARBALL"
    exit 1
fi

echo "nameserver 1.1.1.1" > ubuntu-fs/etc/resolv.conf

# Step 7: Write start script
BIN="start-ubuntu.sh"
echo "[*] Creating start script ($BIN)..."
cat > "$BIN" <<- EOM
#!/bin/bash
cd \$(dirname \$0)
unset LD_PRELOAD
command="proot"
command+=" --link2symlink -0 -r ubuntu-fs"
command+=" -b /dev -b /proc"
command+=" -w /root"
command+=" /usr/bin/env -i HOME=/root PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin TERM=\$TERM LANG=C.UTF-8 /bin/bash --login"
if [ -n "\$1" ]; then
    \$command -c "\$@"
else
    exec \$command
fi
EOM

# Step 8: Make start script executable
chmod +x "$BIN"
echo "[✔] Start script created: ./$BIN"

# Step 9: Copy the Python script into the Ubuntu environment
echo "[*] Copying HATAN BASIC script to Ubuntu environment..."
if [ -f "$HBASIC_SCRIPT" ]; then
    cp "$HBASIC_SCRIPT" "$UBUNTU_DIR/ubuntu-fs/root/hatanbasic.py"
    echo "[✔] hatanbasic.py copied successfully."
    AUTO_RUN=true
else
    echo "⚠️ Warning: hatanbasic.py not found in $HOME/hatanbasic. Skipping auto-run inside Ubuntu."
    AUTO_RUN=false
fi

echo "[✔] Ubuntu installation complete! Launch with ./$BIN"

# Step 10: Run HATAN BASIC inside Ubuntu
echo "[*] Launching Ubuntu and HATAN BASIC setup..."

if [ "$AUTO_RUN" = true ]; then
./start-ubuntu.sh <<'EOF'
# Install Python3 in Ubuntu
apt update -y
apt install python3 -y

# Run the user-defined setup script
if [ -f "/root/hatanbasic.py" ]; then
    python3 /root/hatanbasic.py
else
    echo "Error: hatanbasic.py was not found inside Ubuntu. Exiting Ubuntu."
fi
EOF
else
    ./start-ubuntu.sh
fi
