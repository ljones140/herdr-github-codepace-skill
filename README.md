# Herdr + GitHub Codespaces

A Copilot CLI skill for [Herdr TUI](https://herdr.dev/tui/). Use it to manage
Copilot panes or create and connect GitHub Codespaces from your local Herdr
session. It does not configure the Herdr desktop app.

## Install

```bash
gh skill install ljones140/herdr-github-codepace-skill herdr --agent github-copilot --scope user
```

For a local checkout, run this from its root:

```bash
gh skill install . herdr --from-local --agent github-copilot --scope user
```

If you already maintain a `herdr` skill in your dotfiles, review its install
location before replacing it. The skill installs the helper alongside the
instructions; no separate script installer or PATH change is needed locally.

## Try it

Open Copilot CLI inside Herdr TUI and ask:

- “Show me which Copilot panes in this workspace need my attention.”
- “Connect my existing Codespace `demo-123` to Herdr.”
- “Create a Codespace for `OWNER/REPO` on `main` and connect it to Herdr.”

For Codespace setup, see the [workflow](skills/herdr/references/codespaces.md).
It requires local GitHub CLI authentication, OpenSSH, and a compatible Herdr TUI
binary in the Codespace. It does not install a watchdog or change your dotfiles.

## License

The Herdr instructions are adapted from
[herdrdev/herdr](https://github.com/herdrdev/herdr), licensed under
[Apache-2.0](skills/herdr/LICENSE-APACHE-2.0). The Codespaces-specific additions
are available under the [MIT license](LICENSE).

## Validate

```bash
bash test/codespace-ssh-config.sh
gh skill publish --dry-run
```
