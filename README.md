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

Server: `144.217.6.26`, user: `dismaso`.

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
```bash
./2-use_a_private_key.sh
```
Runs `ssh -i ~/.ssh/school dismaso@144.217.6.26`. It uses only single-character flags and doesn't use `-l`. You will be asked for the key passphrase (`betty`), not a server password; run `ssh-add ~/.ssh/school` once to skip that prompt.

### 3. Client configuration
```bash
./3-ssh_config.sh
ssh school                         # shortcut defined in the config
ssh -v dismaso@144.217.6.26
```
In the verbose output, look for `identity file /home/<you>/.ssh/school` and the `PasswordAuthentication no` setting being applied.

### 4. Grant the CI/CD system access
Add `school.pub` to your own user's `authorized_keys` on the server, with correct permissions:
```bash
cat ~/.ssh/school.pub | ssh dismaso@144.217.6.26 \
  'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys'
```
Check it:
```bash
ssh dismaso@144.217.6.26          # no password prompt
ssh dismaso@144.217.6.26 'stat -c "%a %n" ~/.ssh ~/.ssh/authorized_keys'   # 700, 600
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

## How the key exchange works

1. **Generate a key pair locally** (`0-create_ssh_key_pair.sh`). This creates two mathematically linked keys: the private key `~/.ssh/school`, which stays on my machine and is encrypted with a passphrase, and the public key `~/.ssh/school.pub`, which is safe to share.
2. **Share only the public key** (`1-submit_public_key.sh`). I sent `school.pub` to the IT administrator, who added it as a single line to `~/.ssh/authorized_keys` for my user on the server. The private key never leaves my machine.
3. **Authenticate without a password** (`2-use_a_private_key.sh`). When I connect, the server sends a challenge that only the matching private key can sign. My client signs it locally (after I unlock the key with its passphrase), and the server checks the signature against the public key in `authorized_keys`. No password or private key is sent over the network.
4. **Make it the default** (`3-ssh_config.sh`). The client config always offers `~/.ssh/school` and sets `PasswordAuthentication no`, so the client never falls back to a weaker password login.
5. **Keep it enforced** (`100-puppet_ssh_config.pp`). Puppet resets `~/.ssh/config` to the compliant settings if anyone changes it by hand.
6. **CI/CD access (Task 4).** Anyone (or any deployment system) holding the private key can log in, which is why the server requires strict permissions: `~/.ssh` at `700` and `authorized_keys` at `600`. Otherwise SSH ignores the file.

If the server is missing the key, has it split across several lines, or has the wrong permissions, the login fails with `Permission denied (publickey)`.

## Acknowledgements

I used claude to write this README, 
