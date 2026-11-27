# GitHub Codespaces in Herdr TUI

Run these steps on the local machine. You need an authenticated `gh`, OpenSSH,
and compatible Herdr TUI installations locally and in the Codespace. The
remote `herdr` must be on the non-interactive SSH PATH. The Codespace needs an
SSH server; if the devcontainer does not already provide one, follow
`gh codespace ssh --help`. Do not change the user's devcontainer or install
software without their approval.

## Create a Codespace

Only create one when the user asks. Confirm the repository, branch and machine
size if unspecified; machine sizes and idle time affect billing. If the
repository has multiple devcontainers, confirm the desired devcontainer path.

```bash
gh codespace create -R "$repo" -b "$branch" -m "$machine" --devcontainer-path "$devcontainer"
```

Omit `--devcontainer-path` only if no choice is needed. If `gh` asks for additional
permissions, let the user review and answer. Capture the name returned by `gh`;
never guess from the newest list entry and never repeat creation to recover
from a later connection or setup failure. Check `gh codespace view -c "$name"
--json state` until the named Codespace is `Available`. That does not verify
that dotfiles finished or that Herdr is installed. Check the remote binary
with `gh codespace ssh -c "$name" -- herdr --version`. If setup is still in
progress, report the name and resume from this step. Do not use `create -s` as
the readiness check.

## Connect a named Codespace

Resolve the exact Codespace name with `gh codespace list` if needed. If it is
stopped, ask before starting it; connecting over SSH can start a Codespace.
Never delete one. First-time setup requires the user to add the following
near the top of `~/.ssh/config`, before any `Host` or `Match` blocks:

```sshconfig
Include ~/.ssh/herdr-codespaces/*.conf
```

From the local machine, run the bundled script using its absolute installed path:

```bash
bash "$skill_dir/scripts/herdr-codespace" "$name"
herdr machine status "herdr-cs.$name"
```

Here `skill_dir` is the directory containing the active skill's `SKILL.md`. The
helper writes SSH configuration for just the selected Codespace, accepts a
first-seen host key, and adds a Herdr profile with an alias that survives branch
changes. If the key has changed (for example after a rebuild), stop. Verify the
new key before asking the user to replace any existing key. The helper does not
remove profiles, keys or other SSH configuration. If it reports an existing
`cs.*` profile, use its existing label rather than adding a second profile.

Report the resulting label and whether it is `reachable`. If an existing
profile is unreachable after a restart, inspect its status and guide the user
through Herdr's reconnect flow without disabling or replacing the profile.
If Copilot asks the user to sign in or trust the folder, let them complete those
prompts themselves. Do not relay codes or copy credentials between Codespaces.
