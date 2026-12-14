#!/usr/bin/env bash
# Cross-platform installer for Dunst + Catppuccin Mocha config.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/osiic/dunst/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/osiic/dunst/main/install.sh | bash -s -- --config-only

set -euo pipefail

RAW_CONFIG_URL="${DUNST_RAW_URL:-https://raw.githubusercontent.com/osiic/dunst/main/dunstrc}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/dunst"
TARGET_CONFIG="$CONFIG_DIR/dunstrc"
CONFIG_ONLY=false

for arg in "$@"; do
    case "$arg" in
        --config-only) CONFIG_ONLY=true ;;
        -h|--help)
            cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --config-only   Only deploy dunstrc to ~/.config/dunst/dunstrc (skip package install)
  -h, --help      Show this help message
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

run_priv() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    elif command -v doas >/dev/null 2>&1; then
        doas "$@"
    else
        err "Root privileges required for: $*"
        return 1
    fi
}

install_packages() {
    if command -v dunst >/dev/null 2>&1 && command -v notify-send >/dev/null 2>&1; then
        ok "Dunst and libnotify already installed."
        return 0
    fi

    log "Installing dunst and libnotify..."
    if command -v pacman >/dev/null 2>&1; then
        run_priv pacman -S --needed --noconfirm dunst libnotify
    elif command -v apt-get >/dev/null 2>&1; then
        run_priv apt-get update && run_priv apt-get install -y dunst libnotify-bin
    elif command -v dnf >/dev/null 2>&1; then
        run_priv dnf install -y dunst libnotify
    elif command -v zypper >/dev/null 2>&1; then
        run_priv zypper --non-interactive install dunst libnotify-tools
    elif command -v xbps-install >/dev/null 2>&1; then
        run_priv xbps-install -Sy dunst libnotify
    elif command -v apk >/dev/null 2>&1; then
        run_priv apk add --no-cache dunst libnotify
    else
        warn "Unsupported distro; install 'dunst' and 'libnotify' manually."
    fi
}

deploy_config() {
    mkdir -p "$CONFIG_DIR"

    if [ -L "$TARGET_CONFIG" ]; then
        ok "$TARGET_CONFIG is already a symlink; leaving intact."
        return 0
    fi

    if [ -f "$TARGET_CONFIG" ]; then
        local backup="${TARGET_CONFIG}.backup.$(date +%Y%m%d-%H%M%S)"
        warn "Backing up existing dunstrc to $backup"
        cp "$TARGET_CONFIG" "$backup"
    fi

    local local_source=""
    if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
        local script_dir
        script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        [ -f "$script_dir/dunstrc" ] && local_source="$script_dir/dunstrc"
    fi

    if [ -n "$local_source" ]; then
        log "Copying local dunstrc to $TARGET_CONFIG..."
        cp "$local_source" "$TARGET_CONFIG"
    else
        log "Downloading dunstrc to $TARGET_CONFIG..."
        curl -fsSL "$RAW_CONFIG_URL" -o "$TARGET_CONFIG"
    fi

    ok "Deployed config to $TARGET_CONFIG"
}

main() {
    if [ "$CONFIG_ONLY" = false ]; then
        install_packages
    fi
    deploy_config
    if command -v dunstctl >/dev/null 2>&1 && pgrep -x dunst >/dev/null 2>&1; then
        dunstctl reload >/dev/null 2>&1 || true
    fi
    ok "Dunst Catppuccin Mocha ready!"
}

main "$@"
