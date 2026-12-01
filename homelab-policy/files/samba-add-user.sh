#!/usr/bin/env bash
# Add USER to Samba's password database with the password in PASSWORD_FILE,
# unless it's already there. Run by role_fileserver.
#
#   samba-add-user.sh USER PASSWORD_FILE
#
# The password goes to smbpasswd on stdin, never on a command line. To
# change it, update the secret and remove the user (pdbedit -x USER); the
# next agent run adds it again.
set -euo pipefail

user="$1"
password_file="$2"

if pdbedit -u "$user" >/dev/null 2>&1; then
	exit 0
fi

password="$(<"$password_file")"
printf '%s\n%s\n' "$password" "$password" | smbpasswd -s -a "$user" >/dev/null
echo "Added $user to the Samba password database"
