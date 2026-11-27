#!/usr/bin/env bash
# Configures ~/.ssh/config to use ~/.ssh/school and refuse password authentication
mkdir -p ~/.ssh
chmod 700 ~/.ssh
if [ -f ~/.ssh/config ]; then
	cp ~/.ssh/config ~/.ssh/config.bak
fi
cat > ~/.ssh/config << 'EOF'
Host *
    IdentityFile ~/.ssh/school
    PasswordAuthentication no
EOF
chmod 600 ~/.ssh/config
echo "~/.ssh/config updated: IdentityFile ~/.ssh/school, PasswordAuthentication no"
