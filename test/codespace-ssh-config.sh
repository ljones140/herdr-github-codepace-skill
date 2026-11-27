#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d "$TMPDIR/herdr-skill-test.XXXXXX")"
trap 'rm -f "$scratch/config" "$scratch/generated"; rmdir "$scratch"' EXIT

cat >"$scratch/generated" <<'CONFIG'
Host cs.demo-123.feature-a
    User vscode
    ProxyCommand gh cs ssh -c demo-123 --stdio -- -i ~/.ssh/codespaces.auto
    UserKnownHostsFile=/dev/null
    StrictHostKeyChecking no
    IdentityFile ~/.ssh/codespaces.auto
CONFIG

if [[ ! -f "$root/skills/herdr/scripts/herdr-codespace" ]]; then
  echo 'FAIL: missing Codespace SSH configuration helper' >&2
  exit 1
fi
# shellcheck source=/dev/null
source "$root/skills/herdr/scripts/herdr-codespace"

make_ssh_config demo-123 <"$scratch/generated" >"$scratch/config"
effective="$(ssh -G -F "$scratch/config" herdr-cs.demo-123 2>/dev/null)"
grep -Fxq 'user vscode' <<<"$effective"
grep -Fxq 'proxycommand gh cs ssh -c demo-123 --stdio -- -i ~/.ssh/codespaces.auto' <<<"$effective"
grep -Fxq 'stricthostkeychecking true' <<<"$effective"
grep -Fxq -e "userknownhostsfile $HOME/.ssh/known_hosts" -e 'userknownhostsfile ~/.ssh/known_hosts' <<<"$effective"
echo 'PASS: stable alias resolves through OpenSSH with host verification'

if make_ssh_config other-123 <"$scratch/generated" >"$scratch/config"; then
  echo 'FAIL: accepted SSH configuration for another Codespace' >&2
  exit 1
fi
echo 'PASS: mismatched Codespace is rejected'

if make_ssh_config demo-123 < /dev/null >"$scratch/config"; then
  echo 'FAIL: accepted empty SSH configuration' >&2
  exit 1
fi
echo 'PASS: empty configuration is rejected'
