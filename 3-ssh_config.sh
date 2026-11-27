#!/usr/bin/env bash
# Configures ~/.ssh/config to use ~/.ssh/school and refuse password authentication
mkdir -p ~/.ssh
chmod 700 ~/.ssh
if [ -f ~/.ssh/config ]; then
	cp ~/.ssh/config ~/.ssh/config.bak
fi
cat > ~/.ssh/config << 'CONFIG'
Host school
    HostName 144.217.6.26
    User dismaso
    IdentityFile ~/.ssh/school
    IdentitiesOnly yes

Host *
    IdentityFile ~/.ssh/school
    PasswordAuthentication no
CONFIG
chmod 600 ~/.ssh/config
echo "~/.ssh/config updated: IdentityFile ~/.ssh/school, PasswordAuthentication no"
