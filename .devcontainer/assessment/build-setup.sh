#!/usr/bin/env bash
# Runs once when the codespace image is built. Sets up the sandbox SFTP server.
set -euo pipefail
LIB=/usr/local/lib/assessment

# Shared group so Wellthy's ops login can reach every client folder
getent group sftpdata >/dev/null || groupadd sftpdata

# Fake client account: SFTP only, key only, locked into its own folder
id acme >/dev/null 2>&1 || useradd --no-create-home --shell /usr/sbin/nologin -G sftpdata acme
# Wellthy's own ops login: SFTP only, sees all client folders
id wellthy-ops >/dev/null 2>&1 || useradd --no-create-home --shell /usr/sbin/nologin -G sftpdata wellthy-ops
# The codespace user browses the "bucket" in the file browser, like the S3 console
id vscode >/dev/null 2>&1 && usermod -aG sftpdata vscode

mkdir -p /srv/sftp/acme/inbound /srv/sftp/acme/outbound
chown root:root /srv/sftp /srv/sftp/acme
chmod 755 /srv/sftp /srv/sftp/acme
chown acme:sftpdata /srv/sftp/acme/inbound /srv/sftp/acme/outbound
chmod 2775 /srv/sftp/acme/inbound /srv/sftp/acme/outbound

mkdir -p /etc/ssh/authorized_keys
touch /etc/ssh/authorized_keys/acme /etc/ssh/authorized_keys/wellthy-ops
chmod 755 /etc/ssh/authorized_keys
chmod 644 /etc/ssh/authorized_keys/*

cat > /etc/ssh/sshd_config.d/assessment.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AuthorizedKeysFile /etc/ssh/authorized_keys/%u
Match User acme
    ChrootDirectory /srv/sftp/acme
    ForceCommand internal-sftp -u 0002
    AllowTcpForwarding no
    X11Forwarding no
Match User wellthy-ops
    ChrootDirectory /srv/sftp
    ForceCommand internal-sftp -u 0002
    AllowTcpForwarding no
    X11Forwarding no
EOF

# Host keys are generated at first start so each codespace gets its own
rm -f /etc/ssh/ssh_host_*

install -m 755 "$LIB/register-key" /usr/local/bin/register-key
install -m 755 "$LIB/start-assessment" /usr/local/bin/start-assessment
chmod 755 "$LIB/start-services.sh"
