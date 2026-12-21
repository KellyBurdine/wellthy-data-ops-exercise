#!/usr/bin/env bash
# Runs (as root) every time the codespace starts.
set -euo pipefail
ssh-keygen -A >/dev/null
mkdir -p /run/sshd
grep -q 'sftp.sandbox.wellthy.internal' /etc/hosts \
  || echo '127.0.0.1 sftp.sandbox.wellthy.internal' >> /etc/hosts
pgrep -x sshd >/dev/null || /usr/sbin/sshd
