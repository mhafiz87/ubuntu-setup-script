# Ubuntu Setup Script

A public, idempotent setup script for Ubuntu machines: clone it or pipe it into bash,
and rerunning it updates everything. It personalizes a machine without ever storing
personal data in the repo.

## Language

**Desktop Mode**:
The install profile that also installs GUI apps (Brave in v1).
_Avoid_: GUI mode, full mode

**Headless Mode**:
The install profile that installs no GUI apps; terminal-only by definition.
_Avoid_: terminal-only mode, minimal mode

**Setup Block**:
The marker-delimited region of `~/.bashrc` that this repo owns and rewrites on each run;
everything outside the markers belongs to the user and is never touched.
_Avoid_: snippet, bashrc section

**Rerun-as-updater**:
The contract that `setup.sh` is the installer and the updater: every block compares
installed vs. latest and skips or upgrades, so rerunning is always safe.
_Avoid_: update mode, refresh

**Secrets-out-of-repo**:
The rule that dotfiles source secrets only from untracked files (`~/.bash_secrets`,
`~/.config/zsh/secrets.zsh`); the repo never stores credentials.
_Avoid_: secrets file (bare)
