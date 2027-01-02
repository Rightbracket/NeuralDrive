#!/bin/bash
# Complete the first boot in one privileged process. No new sudo rule is
# required. The wizard has already applied the password and saved its config.
set -eu
umask 077

case "${1:-}" in
    live)
        state=/var/lib/neuraldrive/system
        config=/etc/neuraldrive
        ;;
    fresh)
        # Only the wizard-created staging mount has inactive union entries.
        mountpoint -q /mnt/persistence
        state=/mnt/persistence/var/lib/neuraldrive/rw/system
        config=/mnt/persistence/etc/neuraldrive/rw
        ;;
    *) exit 2 ;;
esac

policy=/etc/sudoers.d/neuraldrive-admin
install -d -m 0700 "$state"
tmp=$(mktemp -d "$state/.setup.XXXXXX")
trap 'rm -f "$tmp/account" "$tmp/policy"; rmdir "$tmp"' EXIT
grep '^neuraldrive-admin:' /etc/shadow > "$tmp/account"
sed 's/NOPASSWD://g' "$policy" > "$tmp/policy"
chmod 0440 "$tmp/policy"
visudo -cf "$tmp/policy"
mv "$tmp/account" "$state/neuraldrive-admin.shadow"
mv "$tmp/policy" "$state/sudoers.d-neuraldrive-admin"
rmdir "$tmp"
trap - EXIT

# Apply the same validated policy that restore-system-files.sh will restore.
install -m 0440 "$state/sudoers.d-neuraldrive-admin" "$policy"
touch "$config/first-boot-complete"
if [ "$1" = fresh ]; then
    umount /mnt/persistence
    systemctl reboot
fi
