#!/bin/bash
# HATAN BASIC Auto Installer + Ubuntu Focal ARM64 for Termux

# Step 1: Update Termux packages
echo "[*] Updating Termux packages..."
pkg update -y && pkg upgrade -y

# Step 2: Install essential packages
echo "[*] Installing essential packages..."
pkg install -y git python python2 php ruby perl nano bash curl wget openssl openssh clang nmap w3m dnsutils net-tools coreutils openjdk-17 proot termux-api

UBUNTU_DIR="$HOME/hatanbasic/termux-ubuntu"
HBASIC_SCRIPT="$HOME/hatanbasic.py"

# Step 3: Clone termux-ubuntu repository if it doesn't exist
if [ -d "$UBUNTU_DIR" ]; then
    echo "[*] termux-ubuntu exists, skipping clone."
else
    mkdir -p "$HOME/hatanbasic"
    git clone https://github.com/Neo-Oli/termux-ubuntu.git "$UBUNTU_DIR"
fi

cd "$UBUNTU_DIR"

# Step 4: Remove any old Ubuntu images
rm -rf ubuntu-fs ubuntu.tar.gz

# Step 5: Download Ubuntu Focal ARM64
TARBALL="ubuntu.tar.gz"
echo "[*] Downloading Ubuntu Focal ARM64..."
wget -O "$TARBALL" "https://cloud-images.ubuntu.com/focal/current/ubuntu-20.04-server-cloudimg-arm64-root.tar.gz"

# Step 6: Extract Ubuntu
mkdir -p ubuntu-fs
echo "[*] Extracting Ubuntu image..."
proot --link2symlink tar -xf "$TARBALL" -C ubuntu-fs --exclude='dev'
echo "nameserver 1.1.1.1" > ubuntu-fs/etc/resolv.conf

# Step 7: Write start script
BIN="start-ubuntu.sh"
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

# --- ADDED: Copy the Python script into the Ubuntu environment ---
echo "[*] Copying HATAN BASIC script to Ubuntu environment..."
if [ -f "$HBASIC_SCRIPT" ]; then
    cp "$HBASIC_SCRIPT" "$UBUNTU_DIR/ubuntu-fs/root/hatanbasic.py"
    echo "[✔] hatanbasic.py copied successfully."
else
    echo "⚠️ Warning: hatanbasic.py not found in $HOME. Skipping auto-run inside Ubuntu."
fi
# -------------------------------------------------------------

echo "[✔] Ubuntu installation complete! Launch with ./$BIN"

# Step 9: Run HATAN BASIC inside Ubuntu
echo "[*] Launching Ubuntu and HATAN BASIC setup..."
./start-ubuntu.sh <<'EOF'
# Install Python3 in Ubuntu (if not already there)
apt update -y
apt install python3 -y

# Run the user-defined setup script
if [ -f "/root/hatanbasic.py" ]; then
    python3 /root/hatanbasic.py
else
    echo "Error: hatanbasic.py was not found inside Ubuntu. Exiting Ubuntu."
fi
EOF
