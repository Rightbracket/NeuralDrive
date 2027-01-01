#!/bin/bash
# Run as root inside a disposable guest after the setup wizard has rebooted.
# This checks the active state without modifying the appliance or printing keys.
set -euo pipefail

if (( EUID != 0 )); then
    echo "Run as root in the test guest" >&2
    exit 1
fi

state=/var/lib/neuraldrive/system
mountpoint -q /var/lib/neuraldrive
test -f /etc/neuraldrive/first-boot-complete
systemctl is-active --quiet neuraldrive-restore-system.service
grep '^neuraldrive-admin:' /etc/shadow | cmp -s - "$state/neuraldrive-admin.shadow"
cmp -s /etc/sudoers.d/neuraldrive-admin "$state/sudoers.d-neuraldrive-admin"
if grep -q NOPASSWD: /etc/sudoers.d/neuraldrive-admin; then
    echo "First-boot admin policy still active" >&2
    exit 1
fi
echo "Restored administrator state"

systemctl is-active --quiet fail2ban
fail2ban-client status sshd >/dev/null
echo "SSH jail running"

# Probe the application, since systemd may report active during a restart loop.
curl --fail --silent --show-error --insecure --max-time 5 \
    --retry 12 --retry-connrefused --retry-delay 5 https://localhost/health \
    | python3 -c 'import json, sys; sys.exit(json.load(sys.stdin).get("status") is not True)'
echo "Open WebUI healthy through Caddy"
