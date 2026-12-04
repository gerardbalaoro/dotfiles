# Gerard's Dotfiles

Packages, tools, and dotfiles managed with mise.

## Before Installing

- **macOS / Linux / WSL:** curl and sudo access.
- **Windows:** WinGet and administrator access when requested.

Connected installation is the default. The installers fetch published files into mise's consumer checkout, separate from development clones.
Global mise configuration links to that checkout. Updates run only when requested.

The installers detect desktops automatically; servers, containers, and WSL get CLI-only setup.
Machine defaults are saved once. To override them, set `env = ["desktop"]` or `env = []`
in `~/.config/mise/miserc.local.toml`.
Desktop selection adds GUI applications, terminal settings, fonts, and Agent Desktop.

## Installation

**macOS / Linux / WSL**

```sh
curl -fsSL https://raw.githubusercontent.com/gerardbalaoro/dotfiles/main/scripts/install.sh | sh
```

**Windows PowerShell**

```powershell
irm https://raw.githubusercontent.com/gerardbalaoro/dotfiles/main/scripts/install.ps1 | iex
```

The installers install Git and mise, then bootstrap the machine without requiring secrets.
On macOS, finish Xcode Command Line Tools installation when prompted.
After setup, log out and back in so startup apps inherit the updated PATH.

From a development checkout, run `./scripts/install.sh --connect` or `.\scripts\install.ps1 -Connect`.
These commands install from GitHub, not from the development checkout.

For deployment without an ongoing connection, run `./scripts/install.sh --once` or `.\scripts\install.ps1 -Once`.
For a downloaded Unix installer, use `sh install.sh --once`.
Apply-once installation retains the consumer checkout but copies standalone global tool configuration.
An existing connected installation must be disconnected before apply-once installation.

The consumer checkout is `$MISE_DATA_DIR/bootstrap-repo`, normally `~/.local/share/mise/bootstrap-repo` on Unix or `%LOCALAPPDATA%\mise\bootstrap-repo` on Windows.
Set `DOTFILES_REPOSITORY` to select another published repository or a branch URL with `?ref=<branch>`.

Existing global configuration is backed up beside `~/.config/mise` before connection.
Machine environment selections carry over to the consumer checkout.
Other existing configuration stays in the backup, including local overrides, custom fragments, and lockfiles.
The installer lists those files for review. It does not activate them as overrides of the published configuration.
Transfer custom settings selectively, and adjust relative includes and paths for their new locations.

## Git Identity and SSH Keys

Sign in to 1Password and enable CLI integration, or authenticate the CLI directly on Linux.
Your vault must contain the `Personal/SSH Key` item referenced in [fnox.toml](fnox.toml).
On WSL, install the Windows 1Password app and CLI, with `op.exe` available on PATH.

Restore identity before committing or using SSH authentication:

```sh
mise run setup:identity
```

Ordinary updates preserve restored identity files and keys.

## Agent Skills

[tools/agents/agents.toml](tools/agents/agents.toml) declares shared skills for Claude Code, Codex, and OpenCode.
Sources use pinned Git revisions; skill contents are downloaded by agentsrc rather than stored here.
Change a manifest revision, commit, and push to publish a skill update.

Bootstrap installs agentsrc through mise, then runs `arc sync -g -y` in its final hook.
To sync separately, run `mise exec -- arc sync -g -y` from outside development checkouts.

Legacy skillshare migration is manual. The manifest currently declares no MCP servers.

`~/.agents/AGENTS.md` is rendered from [tools/agents/AGENTS.md.tera](tools/agents/AGENTS.md.tera).
It adds Boat rules when `boat` is on PATH and Agent Desktop rules when `agent-desktop` is installed.
On WSL, the Agent Desktop rules also apply when the Windows host has `agent-desktop`; agents then run it through `cmd.exe`.
Boat is installed manually. After installing it, run `mise dot apply ~/.agents/AGENTS.md` on connected installations,
or rerun the apply-once installer with `--only dotfiles`.

Skills for working on this repository are declared in [.agents/agents.toml](.agents/agents.toml).
Run `mise exec -- arc sync -y` from the repository root after changing it.

## Updates

From any directory:

```sh
mise bootstrap --update
```

For connected installations, this pulls the consumer checkout and applies setup.
Run it outside development clones to avoid loading project overrides.
For apply-once installations, rerun the apply-once installer to consume published changes.

To try unpublished changes, edit the consumer checkout and run `mise dot apply` for dotfiles or `mise bootstrap` for full setup.
Commit, stash, or discard consumer edits before pulling updates.
Development clones load development tools only; they do not declare machine deployment.

`mise use -g <tool>` writes shared declarations into the connected checkout.
Review, commit, and push those changes to publish them.
Use `config.local.toml` for machine-only configuration.
Use `mise dot add <target>` to capture edits from managed copies; edit template sources directly.

To upgrade installed packages and tools, run `mise bootstrap --upgrade`.
On macOS, also run `brew upgrade`.

## Tests

Run `mise run test` from a development checkout.
The tests use temporary homes and apply dotfiles only; they do not provision the current machine.
