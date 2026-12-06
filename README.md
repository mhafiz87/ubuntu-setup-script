# ubuntu-setup-script

Idempotent setup script for Ubuntu 26.04 LTS (x86_64/arm64, native and WSL).
It is my machine's setup, public so you can borrow or fork it. Rerun it any time:
every install block compares installed vs. latest and skips or upgrades
(rerun-as-updater).

## Quickstart

```bash
curl -fsSL https://raw.githubusercontent.com/mhafiz87/ubuntu-setup-script/main/setup.sh | bash
```

Or clone and run:

```bash
git clone https://github.com/mhafiz87/ubuntu-setup-script
cd ubuntu-setup-script && ./setup.sh
```

The `curl | bash` path clones this repo to `~/repo/ubuntu-setup-script` and runs from
there, so dotfile symlinks always point at a real checkout.

## Flags

| Flag | Effect |
| --- | --- |
| `--desktop` | Desktop Mode: also install GUI apps (Brave) |
| `--headless` | Headless Mode: skip all GUI apps |
| `--yes` | No prompts; accept defaults (non-interactive runs) |
| `--only a,b` | Run only these steps (e.g. `delta,fzf,lsp`); see `--help` for the full list |
| `--help` | Usage |

With no flag you are prompted, and the prompt's default is the auto-detected mode
(`$DISPLAY`/`$WAYLAND_DISPLAY`, WSL-aware).

## What it installs

- **Essentials**: apt update/upgrade, dkms + linux-headers, zip unzip nmap htop
  wl-clipboard xclip openssh-server, git cmake curl build-essential shellcheck
  ninja-build jq bat ripgrep fd-find tree bash-completion libicu-dev,
  pass pinentry-tty gnupg; bash-history dedupe; ufw (allowed SSH, then **prompts**
  before enabling)
- **Shell stack**: zsh + autosuggestions/syntax-highlighting/completions/vi-mode/fzf-tab,
  fzf + lincheney TAB completion, git-delta, starship
- **Runtimes**: uv, nvm + Node 24 (pinned major)
- **Containers**: Docker Engine from the official apt repo (+ compose and buildx
  plugins); daemon enabled via systemd; prompts before adding you to the `docker` group
- **Tools**: herdr, opencode, tree-sitter CLI
- **Editor**: Neovim (+ this repo's `init.lua`)
- **LSP servers**: shfmt, lua-language-server, taplo, marksman, basedpyright, ruff,
  yaml-language-server, bash-language-server
- **Git credentials**: git-credential-manager (gpg store). On an interactive run it offers
  to create the GPG key (ed25519, expires in 1y) and initialize `pass` for it, prompting
  for name and email; the passphrase is pinentry's and never enters the script. Declining,
  or a run that cannot prompt, prints the same steps for later
- **Desktop Mode only**: Brave Browser (AnyDesk: TODO)
- **WSL only** (auto-detected): `/etc/wsl.conf` tweaks (prompts), `code` shim to Windows VS Code

## What it changes in your home

- `~/.bashrc`: a Setup Block is appended (or refreshed) between
  `# >>> ubuntu-setup >>>` / `# <<< ubuntu-setup <<<` markers. Everything outside the
  markers is yours and is never touched. A pre-existing `~/.bashrc` symlink is replaced
  with a real copy first.
- Symlinks (existing regular files are backed up as `.bak` first):
  `~/.zshrc`, `~/.config/starship.toml`, `~/.config/nvim/init.lua` → this checkout.
- `~/.gnupg/gpg-agent.conf`: one `pinentry-program /usr/bin/pinentry-tty` line, appended
  only if missing. Accepting the credential-store prompt also creates a GPG key and
  `~/.password-store/`; both already existing means reruns skip them.

## Secrets stay out of the repo

The Setup Block and `.zshrc` source `~/.bash_secrets` and `~/.config/zsh/secrets.zsh`.
Put tokens there; they are untracked and never committed.

## Warnings

- `ufw` enable is prompted (SSH is allowed first, so remote sessions survive).
- The `docker` group is root-equivalent access; it is added only after asking. On WSL
  without systemd the daemon is not auto-enabled — enable systemd in `/etc/wsl.conf` or
  start `dockerd` manually.
- Bash history is deduplicated on every run.
- Upgrading replaces `/opt/nvim` and any nightly/dev nvim build with latest stable.
- The credential-store GPG key expires after one year, after which `pass` cannot decrypt
  its own store; back up `~/.gnupg/openpgp-revocs.d/` and see `docs/tips.md`.
- Desktop/Headless detection can be wrong for `sudo`-ish or detached contexts; use a flag.

## Development

```bash
shellcheck -S warning setup.sh tests/selftest.sh
shellcheck -S warning --exclude=SC2148,SC1090 bash/bashrc-block.sh
tests/selftest.sh   # checks the Setup Block marker logic on throwaway files
./setup.sh --only delta,fzf   # dev loop: rerun just the step you edited
```

CI (`.github/workflows/lint.yml`) runs the checks on every push. A nightly smoke job
(`.github/workflows/smoke.yml`) installs the full stack headlessly on a throwaway
GitHub runner to catch upstream breakage. If steps fail, the run ends with a
`FAILED steps: ...` summary — fix and rerun; completed steps skip.
See [GLOSSARY.md](GLOSSARY.md) for the canonical terms.

## License

MIT — see [LICENSE](LICENSE).
