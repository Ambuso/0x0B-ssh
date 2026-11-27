# 0x0B. SSH

Set up secure, passwordless SSH access to the SecurePay staging server using an RSA key pair, a hardened client configuration, and Puppet enforcement.

> **Security rule:** the private key (`~/.ssh/school`) is never shared, printed, or committed. Only `school.pub` is shared. `.gitignore` excludes both key files as a safety net.

## Files

| File | Purpose |
|------|---------|
| `0-create_ssh_key_pair.sh` | Creates `~/.ssh` if needed and generates a 4096-bit RSA key pair (`~/.ssh/school`, `~/.ssh/school.pub`) protected by the passphrase `betty` |
| `1-submit_public_key.sh` | Prints `~/.ssh/school.pub` plus a reminder to share only the public key; exits non-zero if the file is missing |
| `2-use_a_private_key.sh` | Connects to the server as your own user with `~/.ssh/school` |
| `3-ssh_config.sh` | Writes `~/.ssh/config` to use `~/.ssh/school` and set `PasswordAuthentication no` (backs up any existing config to `~/.ssh/config.bak`) |
| `100-puppet_ssh_config.pp` | Puppet manifest that enforces the same client config in `~/.ssh/config` |

Replace `<your-username>` below with the server username you were sent on Slack.

## Usage

### 0. Generate the key pair
```bash
./0-create_ssh_key_pair.sh
ls -l ~/.ssh/school ~/.ssh/school.pub
ssh-keygen -l -f ~/.ssh/school.pub      # should report 4096 ... (RSA)
```

### 1. Submit the public key
```bash
./1-submit_public_key.sh
```
Send the printed `ssh-rsa ...` line to the IT administrator.

### 2. Connect with the private key
Either edit the defaults at the top of the script (`SSH_USER`, `SERVER_IP`) so that `./2-use_a_private_key.sh` works with no arguments, or pass them:
```bash
./2-use_a_private_key.sh <your-username> <server-ip>
```
Runs `ssh -i ~/.ssh/school <your-username>@<server-ip>`. It uses only single-character flags and doesn't use `-l`. You will be asked for the key passphrase (`betty`), not a server password; run `ssh-add ~/.ssh/school` once to skip that prompt.

### 3. Client configuration
```bash
./3-ssh_config.sh
ssh -v <your-username>@<server-ip>
```
In the verbose output, look for `identity file /home/<you>/.ssh/school` and the `PasswordAuthentication no` setting being applied.

### 4. Grant the CI/CD system access
Add `school.pub` to your own user's `authorized_keys` on the server, with correct permissions:
```bash
cat ~/.ssh/school.pub | ssh <your-username>@<server-ip> \
  'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys'
```
Check it:
```bash
ssh <your-username>@<server-ip>          # no password prompt
ssh <your-username>@<server-ip> 'stat -c "%a %n" ~/.ssh ~/.ssh/authorized_keys'   # 700, 600
```

### 100. Enforce the config with Puppet
```bash
puppet apply 100-puppet_ssh_config.pp
cat ~/.ssh/config
```
The manifest manages the whole `~/.ssh/config` file (mode `0600`, inside a `0700` `~/.ssh`), so Puppet reverts any manual change on its next run. It finds the home directory of the user running Puppet (`/root` for root, `/home/<user>` otherwise).

## Before submitting
```bash
git ls-files        # school must NOT be listed
```
