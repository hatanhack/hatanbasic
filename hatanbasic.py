#!/usr/bin/python3
import os
import sys
import time

def slowprint(text, delay=0.04):
    """Print text slowly like a typewriter effect"""
    for c in text + '\n':
        sys.stdout.write(c)
        sys.stdout.flush()
        time.sleep(delay)

def install_package(pkg):
    """Install a package using apt inside Ubuntu"""
    result = os.system(f"apt install -y {pkg}")
    if result != 0:
        print(f"⚠️ Failed to install {pkg}, skipping...")

def main():
    os.system("clear")
    print("\033[91mHATAN BASIC - Auto Installer (Ubuntu)\033[0m\n")

    slowprint("\033[93m[+] Updating and upgrading system...\033[0m")
    os.system("apt update -y && apt upgrade -y")

    slowprint("\033[93m[+] Installing essential packages...\033[0m")
    packages = [
        "git",
        "python3",
        "python2",
        "php",
        "ruby",
        "perl",
        "nano",
        "bash",
        "curl",
        "wget",
        "openssl",
        "openssh-client",
        "clang",
        "nmap",
        "w3m",
        "dnsutils",
        "net-tools",
        "coreutils",
        "openjdk-17-jdk",
        "proot",
        "tzdata"
    ]

    for pkg in packages:
        install_package(pkg)

    # Set timezone to Asia/Aden automatically
    os.environ["DEBIAN_FRONTEND"] = "noninteractive"
    os.system("ln -sf /usr/share/zoneinfo/Asia/Aden /etc/localtime")
    os.system("dpkg-reconfigure -f noninteractive tzdata")

    print("\n\033[92m[✔] All packages installed and system configured!\033[0m\n")
    slowprint("\033[95mYour Ubuntu environment in Termux is ready ✔️\033[0m")

    # Do not wait for user input to avoid freezing
    # input("\nPress Enter to exit...")  # commented out

if __name__ == "__main__":
    main()
