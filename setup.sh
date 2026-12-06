#!/usr/bin/env bash
# ubuntu-setup-script: idempotent Ubuntu setup; rerunning updates everything.
# Usage: ./setup.sh [--desktop|--headless] [--yes] [--help]
set -euo pipefail

REPO_URL="${SETUP_REPO_URL:-https://github.com/mhafiz87/ubuntu-setup-script}"
CANONICAL_DIR="$HOME/repo/ubuntu-setup-script"
NODE_MAJOR=24
MARK_START='# >>> ubuntu-setup >>>'
MARK_END='# <<< ubuntu-setup <<<'

MODE=""
ASSUME_YES=0
ONLY=""
FAILED=()

# Valid --only tokens (short names of every run_step target).
VALID_STEPS="essentials zsh delta fzf starship uv herdr opencode tree-sitter node docker nvim gcm lsp desktop wsl dotfiles"

msg() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

usage() {
    cat <<EOF
Usage: setup.sh [--desktop|--headless] [--yes] [--help]

  --desktop   Desktop Mode: also install GUI apps (Brave)
  --headless  Headless Mode: skip all GUI apps
  --yes       Non-interactive: no prompts, accept defaults
  --only      Run only these steps (comma-separated): $VALID_STEPS
              Steps stand on what is already installed; on a fresh machine run
              e.g. --only node,lsp, since nvm is loaded in-process.
  --help      Show this help

Rerun anytime: every install block compares installed vs. latest and skips or upgrades.
EOF
}

is_wsl() { grep -qi microsoft /proc/version; }

is_ubuntu() {
    local id
    id=$(. /etc/os-release && echo "$ID")
    [ "$id" = ubuntu ]
}

# Latest GitHub release tag for owner/repo; non-zero exit on network/rate-limit failure.
gh_latest() { curl -fsS "https://api.github.com/repos/$1/releases/latest" | jq -r .tag_name; }

# Whether prompts are usable: --yes was not passed and stdin is a terminal. Tests
# override has_tty as a seam, since a test run never has a terminal on stdin.
has_tty() { [ -t 0 ]; }

can_prompt() { [ "$ASSUME_YES" != 1 ] && has_tty; }

confirm() {
    [ "$ASSUME_YES" = 1 ] && return 0
    local ans
    read -r -p "$1 [y/N] " ans || return 1
    [[ "$ans" =~ ^[Yy] ]]
}

detect_mode() {
    if [ -n "${WAYLAND_DISPLAY:-}" ] || [ -n "${DISPLAY:-}" ]; then
        echo desktop
    else
        echo headless
    fi
}

choose_mode() {
    [ -n "$MODE" ] && return
    local det ans
    det=$(detect_mode)
    if [ "$ASSUME_YES" = 1 ]; then
        MODE=$det
        return
    fi
    read -r -p "Desktop Mode (GUI apps like Brave)? [y/N] (detected: $det): " ans || ans=""
    case "$ans" in
        [yY]*) MODE=desktop ;;
        [nN]*) MODE=headless ;;
        *) MODE=$det ;;
    esac
}

parse_args() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --desktop) MODE=desktop ;;
            --headless) MODE=headless ;;
            --yes) ASSUME_YES=1 ;;
            --only)
                if [ $# -lt 2 ]; then echo "--only needs a comma-separated step list" >&2; exit 1; fi
                ONLY=$2
                shift
                ;;
            --help | -h) usage; exit 0 ;;
            *) echo "unknown flag: $1" >&2; usage; exit 1 ;;
        esac
        shift
    done
}

validate_only() {
    [ -n "$ONLY" ] || return 0
    ONLY=${ONLY//_/-}
    local t tokens
    IFS=',' read -ra tokens <<<"$ONLY"
    for t in "${tokens[@]}"; do
        if ! grep -qw -- "$t" <<<"$VALID_STEPS"; then
            echo "--only: unknown step '$t'. Valid: $VALID_STEPS" >&2
            exit 1
        fi
    done
}

# Run one install step: skip it when --only is set and it is not listed; on
# failure record the short name and continue (rerun-as-updater makes the retry cheap).
run_step() {
    local fn=$1 short=${1#install_}
    short=${short//_/-}
    if [ -n "$ONLY" ] && ! grep -qw -- "$short" <<<"$ONLY"; then
        msg "skip $short (--only)"
        return 0
    fi
    if "$fn"; then
        return 0
    fi
    FAILED+=("$short")
    msg "FAILED: $short (continuing; fix and rerun when done)"
}

# Running from a checkout: use it. Running via curl | bash: clone (or update) the
# canonical checkout and re-exec from there so both paths share one code path.
bootstrap() {
    local self dir
    self=$(readlink -f "${BASH_SOURCE[0]:-$0}" 2>/dev/null || true)
    dir=$(dirname "${self:-/nonexistent}")
    if [ -f "$dir/GLOSSARY.md" ] && [ -f "$dir/bash/bashrc-block.sh" ]; then
        REPO_DIR=$dir
        return
    fi
    REPO_DIR=$CANONICAL_DIR
    if [ -d "$REPO_DIR/.git" ]; then
        if [ -z "$(git -C "$REPO_DIR" status --porcelain)" ]; then
            msg "Updating $REPO_DIR"
            git -C "$REPO_DIR" pull --ff-only
        else
            msg "WARN: $REPO_DIR has local changes, using it as-is"
        fi
    else
        msg "Cloning $REPO_URL -> $REPO_DIR"
        mkdir -p "$(dirname "$REPO_DIR")"
        git clone --quiet "$REPO_URL" "$REPO_DIR"
    fi
    exec bash "$REPO_DIR/setup.sh" "$@"
}

install_essentials() {
    msg "apt update + upgrade"
    sudo apt-get update -q
    sudo apt-get upgrade -y
    # WSL has no linux-headers package matching its kernel, so skip it there.
    if is_wsl; then
        sudo apt-get install -y dkms
    else
        sudo apt-get install -y dkms "linux-headers-$(uname -r)"
    fi
    # Tools + Programming + Credential Management
    sudo apt-get install -y \
        zip unzip nmap htop wl-clipboard xclip openssh-server \
        git cmake curl build-essential shellcheck ninja-build jq bat ripgrep fd-find tree bash-completion libicu-dev \
        pass pinentry-tty gnupg
    # Allow SSH before enabling the firewall, otherwise enabling over SSH locks you out.
    sudo ufw allow ssh
    if ! sudo ufw status | grep -q "Status: active"; then
        if confirm "Enable the ufw firewall?"; then
            sudo ufw --force enable
        else
            msg "ufw left disabled"
        fi
    fi
    # Dedupe bash history once per run: reverse, keep first (newest) occurrence, restore order.
    local hist="$HOME/.bash_history"
    if [ -f "$hist" ]; then
        tac "$hist" | awk '!seen[$0]++' | tac > "$hist.tmp" && mv "$hist.tmp" "$hist"
    fi
}

install_zsh() {
    msg "zsh + plugins"
    sudo apt-get install -y zsh
    local dir="$HOME/.config/zsh" plugin name
    mkdir -p "$dir"
    for plugin in \
        zsh-users/zsh-autosuggestions \
        zsh-users/zsh-syntax-highlighting \
        zsh-users/zsh-completions \
        jeffreytse/zsh-vi-mode \
        Aloxaf/fzf-tab; do
        name=${plugin##*/}
        [ -d "$dir/$name/.git" ] || git clone --depth 1 "https://github.com/$plugin.git" "$dir/$name"
    done
}

install_delta() {
    msg "git-delta"
    local latest installed
    latest=$(gh_latest dandavison/delta) || { echo "delta: could not determine latest version" >&2; return 1; }
    installed=$(delta --version 2>/dev/null | head -n1 | sed 's/^delta //')
    if [ "$installed" = "$latest" ]; then
        echo "delta $installed is already installed, skipping."
    else
        echo "delta: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/git-delta.deb" \
            "https://github.com/dandavison/delta/releases/latest/download/git-delta_${latest}_amd64.deb"
        sudo apt-get install -y "$HOME/Downloads/git-delta.deb"
        rm -f "$HOME/Downloads/git-delta.deb"
    fi
}

install_fzf() {
    msg "fzf + TAB completion"
    # lincheney's TAB completion script; no releases, so always grab current master.
    curl -fL --progress-bar --create-dirs \
        "https://raw.githubusercontent.com/lincheney/fzf-tab-completion/refs/heads/master/bash/fzf-bash-completion.sh" \
        -o "$HOME/.local/bin/fzf-bash-completion.sh"
    local latest installed
    latest=$(gh_latest junegunn/fzf) || { echo "fzf: could not determine latest version" >&2; return 1; }
    installed=$("$HOME/.fzf/bin/fzf" --version 2>/dev/null | awk '{print $1}')
    if [ "$installed" = "${latest#v}" ]; then
        echo "fzf $installed is already installed, skipping."
    else
        echo "fzf: ${installed:-not installed} -> ${latest#v}"
        # ~/.fzf is a throwaway clone, safe to replace; --branch pins the release tag.
        # --no-completion: TAB belongs to lincheney's script (see Setup Block).
        # --no-update-rc: never let the installer edit ~/.bashrc.
        rm -rf "$HOME/.fzf"
        git clone --depth 1 --branch "$latest" https://github.com/junegunn/fzf.git "$HOME/.fzf" &&
            "$HOME/.fzf/install" --key-bindings --no-completion --no-update-rc
    fi
}

install_starship() {
    msg "starship"
    curl -sS https://starship.rs/install.sh | sh -s -- -y
}

install_uv() {
    msg "uv"
    curl -LsSf https://astral.sh/uv/install.sh | sh
}

install_herdr() {
    msg "herdr"
    curl -fsSL https://herdr.dev/install.sh | sh
}

install_opencode() {
    msg "opencode"
    curl -fsSL https://opencode.ai/v2/install | bash
}

install_tree_sitter() {
    msg "tree-sitter CLI"
    local latest installed
    latest=$(gh_latest tree-sitter/tree-sitter) || { echo "tree-sitter: could not determine latest version" >&2; return 1; }
    installed=$("$HOME/.local/bin/tree-sitter" --version 2>/dev/null | awk '{print $2}')
    # The release also ships legacy .gz assets; the -cli .zip is the current one.
    if [ "$installed" = "${latest#v}" ]; then
        echo "tree-sitter $installed is already installed, skipping."
    else
        echo "tree-sitter: ${installed:-not installed} -> ${latest#v}"
        mkdir -p "$HOME/Downloads"
        # -f so an HTTP error fails instead of saving the error page as the .zip.
        curl -fL --progress-bar -o "$HOME/Downloads/tree-sitter-cli.zip" \
            "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-cli-linux-x64.zip" &&
            unzip -o "$HOME/Downloads/tree-sitter-cli.zip" -d "$HOME/.local/bin" &&
            chmod +x "$HOME/.local/bin/tree-sitter"
        rm -f "$HOME/Downloads/tree-sitter-cli.zip"
    fi
}

install_node() {
    msg "nvm + Node $NODE_MAJOR"
    # nvm's official installer appends to ~/.bashrc, so use the documented manual git
    # install instead; the git tags double as the version check.
    local NVM_DIR="$HOME/.nvm" latest installed node_latest node_installed
    export NVM_DIR
    latest=$(gh_latest nvm-sh/nvm) || { echo "nvm: could not determine latest version" >&2; return 1; }
    installed=$(git -C "$NVM_DIR" describe --tags 2>/dev/null || true)
    if [ "$installed" = "$latest" ]; then
        echo "nvm $installed is already installed, skipping."
    else
        echo "nvm: ${installed:-not installed} -> $latest"
        if [ -d "$NVM_DIR/.git" ]; then
            # Never delete/re-clone ~/.nvm: it holds the installed Node versions.
            git -C "$NVM_DIR" fetch --depth 1 origin "refs/tags/$latest:refs/tags/$latest" &&
                git -C "$NVM_DIR" checkout --quiet "$latest"
        else
            git clone --depth 1 --branch "$latest" https://github.com/nvm-sh/nvm.git "$NVM_DIR"
        fi
    fi

    # Load nvm for this script; nvm.sh has unbound variables, hence the +u guard.
    set +u
    # shellcheck disable=SC1090,SC1091
    \. "$NVM_DIR/nvm.sh" --no-use
    set -u

    # nvm resolves the newest x.y.z for the pinned major from nodejs.org.
    node_latest=$(curl -fsS "https://nodejs.org/dist/index.json" |
        jq -r --arg m "$NODE_MAJOR" 'first(.[] | select(.version | startswith("v" + $m + "."))).version') ||
        node_latest=""
    node_installed=$(nvm version "$NODE_MAJOR")
    if [ -z "$node_latest" ]; then
        echo "node: could not determine latest version" >&2
        return 1
    elif [ "$node_installed" = "$node_latest" ]; then
        echo "node $node_installed is already installed, skipping."
    else
        echo "node: $node_installed -> $node_latest"
        nvm install "$NODE_MAJOR" && nvm alias default "$NODE_MAJOR"
    fi
}

install_docker() {
    msg "docker"
    # Docker ships only through its own apt repo, so "latest" is whatever that
    # repo offers: set the repo up, then compare Installed vs. Candidate instead
    # of gh_latest (whose tags lag the apt repo).
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg |
        sudo gpg --yes --dearmor --output /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" |
        sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
    sudo apt-get update -q
    # Distro docker providers conflict with docker-ce (Docker's documented
    # pre-install list). containerd/runc stay: they are docker-ce's own
    # dependencies, and removing them would break an existing install.
    local pkg
    for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker; do
        if dpkg -s "$pkg" >/dev/null 2>&1; then
            sudo apt-get remove -y "$pkg"
        fi
    done
    local policy installed candidate
    policy=$(apt-cache policy docker-ce 2>/dev/null || true)
    installed=$(awk '/Installed:/{print $2}' <<<"$policy")
    candidate=$(awk '/Candidate:/{print $2}' <<<"$policy")
    if [ "$installed" = "(none)" ]; then
        installed=""
    fi
    if [ -z "$candidate" ] || [ "$candidate" = "(none)" ]; then
        echo "docker: no docker-ce candidate in apt (repo setup failed?)" >&2
        return 1
    elif [ "$installed" = "$candidate" ]; then
        echo "docker $installed is already installed, skipping."
    else
        echo "docker: ${installed:-not installed} -> $candidate"
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    fi
    # Enable the daemon at boot when systemd is up; on WSL without systemd just
    # say so instead of failing the step.
    if [ -d /run/systemd/system ]; then
        sudo systemctl enable --now docker
    else
        msg "systemd not running; start docker manually or enable systemd on WSL"
    fi
    # The docker group is root-equivalent, so it is asked for, like ufw.
    if ! id -nG "$USER" | grep -qw docker; then
        if confirm "Add $USER to the docker group (root-equivalent access)?"; then
            sudo usermod -aG docker "$USER"
            msg "group takes effect at next login"
        else
            msg "docker group left unchanged; use sudo docker for now"
        fi
    fi
}

install_nvim() {
    msg "neovim"
    local latest installed
    latest=$(gh_latest neovim/neovim) || { echo "nvim: could not determine latest version" >&2; return 1; }
    installed=$("$HOME/.local/bin/nvim" --version 2>/dev/null | head -n1 | sed 's/^NVIM //')
    # A nightly/dev build never matches the tag, so it gets replaced by latest stable.
    if [ "$installed" = "$latest" ]; then
        echo "nvim $installed is already installed, skipping."
    else
        echo "nvim: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/nvim.tar.gz" \
            "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz"
        sudo mkdir -p /opt/nvim
        sudo tar -xzf "$HOME/Downloads/nvim.tar.gz" -C /opt/nvim --strip-components=1
        # ~/.local/bin is already on PATH; ln -sf atomically swaps versions on upgrade.
        ln -sf /opt/nvim/bin/nvim "$HOME/.local/bin/nvim"
        mkdir -p "$HOME/.local/share/man/man1"
        ln -sf /opt/nvim/share/man/man1/nvim.1 "$HOME/.local/share/man/man1/nvim.1"
        rm -f "$HOME/Downloads/nvim.tar.gz"
    fi
}

# Fallback for runs that cannot prompt (--yes, no TTY, curl | bash): print the
# personal one-time steps, never run them.
print_gpg_credential_store_steps() {
    cat <<'EOF'
To enable the gpg credential store, run once in a terminal:
  gpg --quick-generate-key "<Name> <email>" default default 1y
  gpg --list-secret-keys --keyid-format=long   # copy the fingerprint
  pass init <fingerprint>
Then verify with: git-credential-manager diagnose --no-ui
Back up the revocation certificate in ~/.gnupg/openpgp-revocs.d/
EOF
}

# Print the fingerprint of the first secret key, reading gpg --with-colons output on
# stdin. A fingerprint (not the short id after "ed25519/") is what pass stores, so keys
# sharing a UID still resolve to the right one.
first_fpr_of_sec() {
    awk -F: '$1 == "sec" { seen = 1; next } seen && $1 == "fpr" { print $10; exit }'
}

# A GPG UID needs a non-empty name and a bare user@host email.
valid_gpg_uid() {
    [ -n "$1" ] && [[ "$2" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]]
}

# One-time personal setup for the gpg credential store: an ed25519 secret key (1y)
# plus a pass store pointed at its fingerprint. Name and email are prompted with
# git's global identity as the default; the passphrase never enters this script
# (pinentry owns it). Declining or a run that cannot prompt prints the manual steps
# and is not a failure; a real gpg or pass error returns 1 so run_step records gcm.
# Reruns converge silently: keygen and pass init each have their own guard.
configure_gpg_credential_store() {
    local name email dname demail keyid
    if ! command -v pass >/dev/null; then
        echo "gpg store: pass not found (Essentials install failed?), aborting." >&2
        return 1
    fi
    # Key generation without a reachable pinentry fails with an agent timeout, so
    # never attempt it here.
    if ! can_prompt; then
        msg "gpg credential store: non-interactive run, leaving the one-time steps to you"
        print_gpg_credential_store_steps
        return 0
    fi

    if gpg --list-secret-keys 2>/dev/null | grep -q '^sec'; then
        echo "GPG secret key already present, skipping keygen."
    else
        if ! confirm "Create a GPG key (ed25519, expires in 1y) for the gpg credential store?"; then
            print_gpg_credential_store_steps
            return 0
        fi
        dname=$(git config --global user.name 2>/dev/null || true)
        demail=$(git config --global user.email 2>/dev/null || true)
        read -r -p "Name for the GPG key${dname:+ [$dname]}: " name ||
            { print_gpg_credential_store_steps; return 0; }
        read -r -p "Email for the GPG key${demail:+ [$demail]}: " email ||
            { print_gpg_credential_store_steps; return 0; }
        name=${name:-$dname}
        email=${email:-$demail}
        if ! valid_gpg_uid "$name" "$email"; then
            echo "gpg store: a name and a valid user@host email are needed; nothing created." >&2
            print_gpg_credential_store_steps
            return 0
        fi
        # No --batch: it still prompts through pinentry (and times out), and the
        # loopback workaround for that would leave the key unprotected.
        gpg --quick-generate-key "${name} <${email}>" default default 1y || return 1
        msg "Back up the revocation certificate in ~/.gnupg/openpgp-revocs.d/"
    fi

    if [ -f "$HOME/.password-store/.gpg-id" ]; then
        echo "pass store already initialized, skipping pass init."
    else
        keyid=$(gpg --list-secret-keys --with-colons --fingerprint | first_fpr_of_sec)
        if [ -z "$keyid" ]; then
            echo "gpg store: could not read a secret key fingerprint." >&2
            return 1
        fi
        pass init "$keyid" || return 1
        echo "pass store initialized with key ${keyid: -8}."
    fi

    # Smoke test: encrypt + decrypt a throwaway entry. gpg-agent asks for the
    # passphrase here, which is the same path a later push takes.
    if ! { printf 'ok\n' | pass insert -e -m _setup-probe &&
        [ "$(pass show _setup-probe)" = "ok" ]; }; then
        echo "gpg store: pass could not decrypt its own entry (wrong key or locked agent?)" >&2
        pass rm -f _setup-probe >/dev/null 2>&1
        return 1
    fi
    pass rm -f _setup-probe >/dev/null 2>&1

    if confirm "Run git-credential-manager diagnose --no-ui?"; then
        # Not fatal: warnings here usually mean GitHub was simply never signed into.
        git-credential-manager diagnose --no-ui || msg "diagnose reported problems (see above)"
    fi
    return 0
}

install_gcm() {
    msg "git-credential-manager"
    # Only needed for HTTPS remotes; SSH remotes need no credential helper.
    local latest installed ARCH
    latest=$(gh_latest git-ecosystem/git-credential-manager) ||
        { echo "gcm: could not determine latest version" >&2; return 1; }
    # --version prints e.g. "3.0.2+<sha>", so take the last field and drop +metadata.
    installed=$(git-credential-manager --version 2>/dev/null | awk '{print $NF}' | cut -d+ -f1)
    if [ "$installed" = "${latest#v}" ]; then
        echo "git-credential-manager $installed is already installed, skipping install."
    else
        case "$(uname -m)" in
            x86_64) ARCH="x64" ;;
            aarch64 | arm64) ARCH="arm64" ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
        esac
        echo "git-credential-manager: ${installed:-not installed} -> ${latest#v}"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/gcm.deb" \
            "https://github.com/git-ecosystem/git-credential-manager/releases/latest/download/gcm-linux-${ARCH}-${latest#v}.deb"
        sudo apt-get install -y "$HOME/Downloads/gcm.deb"
        rm -f "$HOME/Downloads/gcm.deb"
    fi

    # pinentry: reuse pinentry-tty from Essentials; grep guard makes re-runs safe.
    # This must happen before any key generation: the passphrase prompt is pinentry's
    # and a gpg-agent already running with the old config would prompt nowhere visible.
    mkdir -p "$HOME/.gnupg"
    grep -qxF 'pinentry-program /usr/bin/pinentry-tty' "$HOME/.gnupg/gpg-agent.conf" 2>/dev/null ||
        echo 'pinentry-program /usr/bin/pinentry-tty' >> "$HOME/.gnupg/gpg-agent.conf"
    gpgconf --kill gpg-agent 2>/dev/null || true

    # git config: global only.
    git-credential-manager configure
    git config --global credential.credentialStore gpg
    git config --global credential.guiPrompt false

    configure_gpg_credential_store
}

install_lsp() {
    install_shfmt
    install_lua_ls
    install_taplo
    install_marksman
    install_uv_lsp basedpyright
    install_uv_lsp ruff
    install_npm_lsp yaml-language-server
    install_npm_lsp bash-language-server
    install_npm_lsp @github/copilot-language-server copilot-language-server
}

install_shfmt() {
    msg "shfmt"
    local latest installed ARCH
    latest=$(gh_latest mvdan/sh) || { echo "shfmt: could not determine latest version" >&2; return 1; }
    installed=$(shfmt --version 2>/dev/null | awk '{print $NF}')
    # Tag and --version are identical (v3.14.1); asset embeds the whole tag.
    if [ "$installed" = "$latest" ]; then
        echo "shfmt $installed is already installed, skipping."
    else
        case "$(uname -m)" in
            x86_64) ARCH="amd64" ;;
            aarch64 | arm64) ARCH="arm64" ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
        esac
        echo "shfmt: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/shfmt" \
            "https://github.com/mvdan/sh/releases/latest/download/shfmt_${latest}_linux_${ARCH}"
        chmod +x "$HOME/Downloads/shfmt"
        # mv atomically replaces the old binary, safe even while an editor runs shfmt.
        mv -f "$HOME/Downloads/shfmt" "$HOME/.local/bin/shfmt"
    fi
}

install_lua_ls() {
    msg "lua-language-server"
    local latest installed ARCH
    latest=$(gh_latest LuaLS/lua-language-server) || { echo "lua-language-server: could not determine latest version" >&2; return 1; }
    installed=$(lua-language-server --version 2>/dev/null | awk '{print $NF}')
    # Tag and --version are both bare (3.19.2); asset lua-language-server-<ver>-linux-<arch>.tar.gz
    if [ "$installed" = "$latest" ]; then
        echo "lua-language-server $installed is already installed, skipping."
    else
        case "$(uname -m)" in
            x86_64) ARCH="x64" ;;
            aarch64 | arm64) ARCH="arm64" ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
        esac
        echo "lua-language-server: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/lua-language-server.tar.gz" \
            "https://github.com/LuaLS/lua-language-server/releases/latest/download/lua-language-server-${latest}-linux-${ARCH}.tar.gz"
        rm -rf "$HOME/.local/share/lua-language-server"
        mkdir -p "$HOME/.local/share/lua-language-server"
        tar -xf "$HOME/Downloads/lua-language-server.tar.gz" -C "$HOME/.local/share/lua-language-server"
        ln -sf "$HOME/.local/share/lua-language-server/bin/lua-language-server" "$HOME/.local/bin/lua-language-server"
        rm -f "$HOME/Downloads/lua-language-server.tar.gz"
    fi
}

install_taplo() {
    msg "taplo"
    local latest installed ARCH
    latest=$(gh_latest tamasfe/taplo) || { echo "taplo: could not determine latest version" >&2; return 1; }
    installed=$(taplo --version 2>/dev/null | awk '{print $NF}')
    # Tag is bare (0.10.0); asset names are stable: taplo-linux-x86_64.gz / -aarch64.gz
    if [ "$installed" = "$latest" ]; then
        echo "taplo $installed is already installed, skipping."
    else
        case "$(uname -m)" in
            x86_64) ARCH="x86_64" ;;
            aarch64 | arm64) ARCH="aarch64" ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
        esac
        echo "taplo: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        # gunzip in Downloads, not in ~/.local/bin, so no stray .gz/binary pair lands there
        curl -fL --progress-bar -o "$HOME/Downloads/taplo.gz" \
            "https://github.com/tamasfe/taplo/releases/latest/download/taplo-linux-${ARCH}.gz"
        gunzip -f "$HOME/Downloads/taplo.gz"
        chmod +x "$HOME/Downloads/taplo"
        mv -f "$HOME/Downloads/taplo" "$HOME/.local/bin/taplo"
    fi
}

install_marksman() {
    msg "marksman"
    local latest installed ARCH
    latest=$(gh_latest artempyanykh/marksman) || { echo "marksman: could not determine latest version" >&2; return 1; }
    installed=$(marksman --version 2>/dev/null | awk '{print $NF}')
    # Tags are dates (2026-02-08) and --version prints the identical string.
    if [ "$installed" = "$latest" ]; then
        echo "marksman $installed is already installed, skipping."
    else
        case "$(uname -m)" in
            x86_64) ARCH="x64" ;;
            aarch64 | arm64) ARCH="arm64" ;;
            *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
        esac
        echo "marksman: ${installed:-not installed} -> $latest"
        mkdir -p "$HOME/Downloads"
        curl -fL --progress-bar -o "$HOME/Downloads/marksman" \
            "https://github.com/artempyanykh/marksman/releases/latest/download/marksman-linux-${ARCH}"
        chmod +x "$HOME/Downloads/marksman"
        mv -f "$HOME/Downloads/marksman" "$HOME/.local/bin/marksman"
    fi
}

# npm-hosted language servers (official channel for these; upstream ships no release archives).
# Optional second arg: CLI command name, when it differs from the package name
# (e.g. scoped packages like @github/copilot-language-server).
install_npm_lsp() {
    local pkg=$1 bin=${2:-$1} latest installed
    msg "$pkg"
    if ! command -v npm >/dev/null; then
        echo "$pkg: npm not found (nvm/NodeJS install failed?), aborting." >&2
        return 1
    fi
    latest=$(npm view "$pkg" version 2>/dev/null) || latest=""
    installed=$("$bin" --version 2>/dev/null | awk '{print $NF}')
    if [ -z "$latest" ]; then
        echo "$pkg: could not determine latest version (network or npm registry issue)" >&2
        return 1
    elif [ "$installed" = "$latest" ]; then
        echo "$pkg $installed is already installed, skipping."
    else
        echo "$pkg: ${installed:-not installed} -> $latest"
        npm install -g "$pkg"
    fi
}

# PyPI-hosted language servers, installed as isolated uv tools into ~/.local/bin
# (official channel for these; upstream ships no release archives). The PyPI name
# doubles as the console script name for both basedpyright and ruff.
install_uv_lsp() {
    local pkg=$1 latest installed
    msg "$pkg"
    if ! command -v uv >/dev/null; then
        echo "$pkg: uv not found (uv install failed?), aborting." >&2
        return 1
    fi
    latest=$(curl -fsS "https://pypi.org/pypi/$pkg/json" | jq -r '.info.version') || latest=""
    # basedpyright prints a second "based on pyright ..." line, so only the first counts.
    installed=$("$HOME/.local/bin/$pkg" --version 2>/dev/null | head -n1 | awk '{print $NF}')
    if [ -z "$latest" ]; then
        echo "$pkg: could not determine latest version (network or PyPI issue)" >&2
        return 1
    elif [ "$installed" = "$latest" ]; then
        echo "$pkg $installed is already installed, skipping."
    else
        echo "$pkg: ${installed:-not installed} -> $latest"
        # --force: `uv tool install` refuses to overwrite an existing tool env.
        uv tool install --force "$pkg"
    fi
}

install_desktop() {
    if [ "$MODE" != desktop ]; then
        msg "Headless Mode: skipping GUI apps"
        return
    fi
    msg "Brave Browser"
    if dpkg -s brave-browser >/dev/null 2>&1; then
        echo "brave-browser is already installed, skipping."
    else
        curl -fsSL https://dl.brave.com/browser/deb/brave-browser-archive-keyring.gpg |
            sudo tee /usr/share/keyrings/brave-browser-archive-keyring.gpg >/dev/null
        echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" |
            sudo tee /etc/apt/sources.list.d/brave-browser-release.list
        sudo apt-get update -q
        sudo apt-get install -y brave-browser
    fi
    # TODO: AnyDesk install (official apt repo), same guard style as Brave.
}

install_wsl() {
    is_wsl || return 0
    if ! grep -q '^\[interop\]' /etc/wsl.conf 2>/dev/null; then
        if confirm "Apply WSL tweaks to /etc/wsl.conf (Windows PATH off, resolv.conf manual)?"; then
            sudo tee -a /etc/wsl.conf >/dev/null <<'EOF'

[network]
generateResolvConf = false

[interop]
enabled = true
appendWindowsPath = false
EOF
            msg "Restart WSL (wsl --shutdown) for /etc/wsl.conf to take effect"
        fi
    fi
    # code shim -> the Windows VS Code install.
    if [ ! -e "$HOME/.local/bin/code" ]; then
        local wuser
        wuser=$(wslvar USERNAME 2>/dev/null || true)
        if [ -n "$wuser" ]; then
            cat > "$HOME/.local/bin/code" <<EOF
#!/usr/bin/env bash
exec "/mnt/c/Users/$wuser/AppData/Local/Programs/Microsoft VS Code/bin/code" "\$@"
EOF
            chmod +x "$HOME/.local/bin/code"
        fi
    fi
}

# Replace the marker-delimited Setup Block in $1 with the content of file $2,
# appending it at EOF when no complete block exists. Lines outside the markers
# are never touched; a symlink is materialized first so writes can't reach
# through it into another repo's dotfile.
apply_setup_block() {
    local target=$1 block=$2 start end real
    if [ -L "$target" ]; then
        real=$(readlink -f "$target")
        rm "$target"
        if [ -f "$real" ]; then
            cp "$real" "$target"
        else
            : > "$target"
        fi
    fi
    [ -e "$target" ] || : > "$target"
    start=$(grep -nF "$MARK_START" "$target" | head -1 | cut -d: -f1 || true)
    end=$(grep -nF "$MARK_END" "$target" | tail -1 | cut -d: -f1 || true)
    if [ -n "$start" ] && [ -n "$end" ] && [ "$start" -lt "$end" ]; then
        {
            head -n $((start - 1)) "$target"
            cat "$block"
            tail -n +"$((end + 1))" "$target"
        } > "$target.ust.tmp"
        mv "$target.ust.tmp" "$target"
    else
        printf '\n' >> "$target"
        cat "$block" >> "$target"
    fi
}

# Symlink $REPO_DIR/$1 -> $2; an existing regular file is backed up as .bak first.
symlink_config() {
    local target=$2
    mkdir -p "$(dirname "$target")"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        cp "$target" "$target.bak"
    fi
    ln -sf "$REPO_DIR/$1" "$target"
}

install_dotfiles() {
    msg "dotfiles"
    apply_setup_block "$HOME/.bashrc" "$REPO_DIR/bash/bashrc-block.sh"
    symlink_config "zsh/.zshrc" "$HOME/.zshrc"
    symlink_config "starship/starship.toml" "$HOME/.config/starship.toml"
    # Symlink the whole nvim dir so its lua/ folder stays on the runtimepath.
    if [ -d "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
        mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak"
    fi
    ln -sfn "$REPO_DIR/nvim" "$HOME/.config/nvim"
}

main() {
    parse_args "$@"
    validate_only
    if ! is_ubuntu; then
        echo "This script targets Ubuntu (apt + ufw). Aborting." >&2
        exit 1
    fi
    bootstrap "$@"
    choose_mode
    msg "Mode: $MODE$([ "$(detect_mode)" = headless ] && echo ", detected: headless" || true)"

    # Have ~/.local/bin on PATH before anything gets installed there.
    mkdir -p "$HOME/.local/bin"
    export PATH="$HOME/.local/bin:$PATH"
    sudo -v

    run_step install_essentials
    run_step install_zsh
    run_step install_delta
    run_step install_fzf
    run_step install_starship
    run_step install_uv
    run_step install_herdr
    run_step install_opencode
    run_step install_tree_sitter
    run_step install_node
    run_step install_docker
    run_step install_nvim
    run_step install_gcm
    run_step install_lsp
    run_step install_desktop
    run_step install_wsl
    run_step install_dotfiles

    if [ ${#FAILED[@]} -gt 0 ]; then
        msg "FAILED steps: ${FAILED[*]} - fix the cause and rerun (completed steps skip)"
        exit 1
    fi
    msg "Done. Open a new shell (or 'source ~/.bashrc') to pick up the Setup Block."
}

# Run only when executed directly; sourcing (tests/selftest.sh) loads functions only.
if [[ "${BASH_SOURCE[0]:-$0}" == "$0" ]]; then
    main "$@"
fi
