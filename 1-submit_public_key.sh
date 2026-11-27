#!/usr/bin/env bash
# Displays the public key ~/.ssh/school.pub for submission to the IT administrator
PUB_KEY=~/.ssh/school.pub
if [ ! -f "$PUB_KEY" ]; then
	echo "Error: $PUB_KEY not found. Run ./0-create_ssh_key_pair.sh first." >&2
	exit 1
fi
cat "$PUB_KEY"
echo "REMINDER: Send ONLY this public key. Never share your private key."
