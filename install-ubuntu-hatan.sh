#!/bin/bash
set -e

echo "======================================="
echo "     🚀 HATAN Ubuntu Auto Installer"
echo "======================================="

# Prevent any interactive prompts
export DEBIAN_FRONTEND=noninteractive
export TZ=Asia/Aden

# Update and upgrade system
echo "[*] Updating and upgrading system..."
apt-get update -y
apt-get upgrade -y

# Install essential packages
echo "[*] Installing essential packages..."
apt-get install -y git python3 python2 sudo wget curl proot tar

# Prepare directories
echo "[*] Preparing directories..."
mkdir -p termux-ubuntu

# Clean old files
echo "[*] Cleaning up old files..."
rm -f ubuntu.tar.gz

# Download Ubuntu Focal ARM64 image
echo "[*] Downloading Ubuntu Focal ARM64..."
wget -O ubuntu.tar.gz https://cdimage.ubuntu.com/ubuntu-base/releases/20.04.5/release/ubuntu-base-20.04.5-base-arm64.tar.gz

# Extract Ubuntu image
echo "[*] Extracting Ubuntu image..."
proot --link2symlink tar -xzf ubuntu.tar.gz -C termux-ubuntu

# Create start script
echo "[*] Creating start script..."
cat > ./start-ubuntu.sh << 'EOF'
#!/bin/bash
unset LD_PRELOAD
proot -S ./termux-ubuntu /bin/bash
EOF
chmod +x ./start-ubuntu.sh

# Copy HATAN BASIC script
echo "[*] Copying HATAN BASIC script..."
cp hatanbasic.py termux-ubuntu/

echo "[✔] Ubuntu installation complete!"
echo "[*] Launching Ubuntu environment..."
./start-ubuntu.sh
