#!/bin/bash
set -e

echo "======================================="
echo "     🚀 HATAN Ubuntu Full Installer"
echo "======================================="

pkg update -y
pkg upgrade -y
pkg install -y proot wget tar curl git

export DEBIAN_FRONTEND=noninteractive
export TZ=Asia/Aden

mkdir -p ~/termux-ubuntu
mkdir -p ~/termux-ubuntu/tmp
chmod 1777 ~/termux-ubuntu/tmp
export TMPDIR=~/termux-ubuntu/tmp

rm -f ubuntu.tar.gz

echo "[*] Downloading Ubuntu Focal ARM64..."
wget -O ubuntu.tar.gz https://cdimage.ubuntu.com/ubuntu-base/releases/20.04.5/release/ubuntu-base-20.04.5-base-arm64.tar.gz

echo "[*] Extracting Ubuntu image..."
proot --link2symlink tar -xzf ubuntu.tar.gz -C ~/termux-ubuntu

echo "[*] Creating start script..."
cat > ~/start-ubuntu.sh << 'EOF'
#!/bin/bash
unset LD_PRELOAD
export TMPDIR=~/termux-ubuntu/tmp
mkdir -p $TMPDIR
proot -0 -r ~/termux-ubuntu \
      -b /dev/ -b /proc/ -b /sys/ -b /data/data/com.termux/files/home \
      /bin/bash --login -c "/bin/bash"
EOF
chmod +x ~/start-ubuntu.sh

echo "[*] Installing essential packages inside Ubuntu..."
~/start-ubuntu.sh << 'END_INSTALL'
apt update -y
apt upgrade -y
apt install -y sudo nano wget curl iproute2 net-tools python3 python2 git
locale-gen en_US.UTF-8
END_INSTALL

if [ -f hatanbasic.py ]; then
    echo "[*] Copying HATAN BASIC script..."
    cp hatanbasic.py ~/termux-ubuntu/
fi

echo "[✔] Ubuntu installation complete!"
echo "[*] To start Ubuntu, run: ./start-ubuntu.sh"
