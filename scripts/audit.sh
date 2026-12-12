#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C PATH="$PATH:/usr/local/bin"

emit() { local d=${5-}; printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "${d//[$'\t\n']/ }"; }
have() { command -v "$1" >/dev/null 2>&1;}

check_ssh() {
  local cfg
  if ! have sshd || ! cfg=$(sshd -T 2>/dev/null); then
    emit SKIP info ssh "SSH settings" "sshd missing, or run with sudo"
    return
  fi
  if grep -qx 'permitrootlogin yes' <<<"$cfg"; then
    emit FAIL high ssh_root "SSH root login with password allowed" "PermitRootLogin yes"
  else
    emit PASS high ssh_root "SSH root password login restricted"
  fi
  if grep -qx 'passwordauthentication yes' <<<"$cfg"; then
    emit WARN medium ssh_password "SSH password authentication enabled" "PasswordAuthentication yes"
  else
    emit PASS medium ssh_password "SSH password authentication disabled"
  fi
}
