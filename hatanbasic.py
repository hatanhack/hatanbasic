cat > hatanbasic.py << 'EOF'
#!/usr/bin/env python3
"""
HATAN BASIC - installer script (Python3)
This script runs apt updates and installs a curated list of packages.
Designed to be run inside the Ubuntu proot environment or directly in Termux.
"""

import subprocess
import sys
import shutil
import os
from pathlib import Path

LOG = Path.home() / 'hatanbasic_install.log'

PACKAGES = [
    'git', 'python3', 'python3-dev', 'build-essential', 'nano', 'bash',
    'python2', 'php', 'ruby', 'perl', 'openjdk-17-jdk',
    'curl', 'wget', 'openssl', 'openssh-client', 'nmap', 'dnsutils', 'net-tools', 'w3m',
    'clang', 'coreutils', 'proot', 'termux-api'
]

def run(cmd, check=True):
    print('> ' + ' '.join(cmd))
    with LOG.open('a') as f:
        f.write('RUN: ' + ' '.join(cmd) + '\n')
    return subprocess.run(cmd, check=check)

if __name__ == '__main__':
    print('HATAN BASIC — starting installation')
    LOG.write_text('HATAN BASIC installation log\n')

    try:
        run(['apt', 'update'])
        run(['apt', 'upgrade', '-y'])
    except subprocess.CalledProcessError:
        print('apt update/upgrade failed — continuing')

    chunk = 8
    for i in range(0, len(PACKAGES), chunk):
        group = PACKAGES[i:i+chunk]
        try:
            run(['apt', 'install', '-y'] + group)
        except subprocess.CalledProcessError:
            print(f'Failed to install group: {group} — retrying individually')
            for pkg in group:
                try:
                    run(['apt', 'install', '-y', pkg])
                except subprocess.CalledProcessError:
                    print(f'Failed to install package: {pkg} — skipping')

    print('\nInstallation finished. See log at', LOG)
EOF
