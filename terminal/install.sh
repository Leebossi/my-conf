#!/usr/bin/env bash
# Sets up zsh + oh-my-zsh + powerlevel10k + zsh-autosuggestions on a new host,
# then installs this repo's .zshrc / .p10k.zsh. Safe to re-run.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

log() { printf '==> %s\n' "$1"; }

install_zsh() {
  if command -v zsh >/dev/null 2>&1; then
    log "zsh already installed"
    return
  fi

  case "$(uname -s)" in
    Darwin)
      if ! command -v brew >/dev/null 2>&1; then
        echo "Homebrew not found. Install it from https://brew.sh then re-run this script." >&2
        exit 1
      fi
      log "Installing zsh via Homebrew"
      brew install zsh
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        log "Installing zsh via apt"
        sudo apt-get update
        sudo apt-get install -y zsh
      else
        echo "No supported package manager found. Install zsh manually then re-run this script." >&2
        exit 1
      fi
      ;;
    *)
      echo "Unsupported OS: $(uname -s). Install zsh manually then re-run this script." >&2
      exit 1
      ;;
  esac
}

install_oh_my_zsh() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    log "oh-my-zsh already installed"
    return
  fi
  log "Installing oh-my-zsh"
  # KEEP_ZSHRC: don't let the installer touch ~/.zshrc, we install our own below.
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
}

clone_or_update() {
  local repo_url="$1" dest="$2" name="$3"
  if [ -d "$dest" ]; then
    log "Updating $name"
    git -C "$dest" pull --ff-only --quiet
  else
    log "Installing $name"
    git clone --depth=1 --quiet "$repo_url" "$dest"
  fi
}

install_dotfile() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] && ! cmp -s "$src" "$dest"; then
    local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    log "Backing up existing $(basename "$dest") to $(basename "$backup")"
    cp "$dest" "$backup"
  fi
  cp "$src" "$dest"
}

install_zsh
install_oh_my_zsh
clone_or_update "https://github.com/zsh-users/zsh-autosuggestions.git" \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions" "zsh-autosuggestions plugin"
clone_or_update "https://github.com/romkatv/powerlevel10k.git" \
  "$ZSH_CUSTOM/themes/powerlevel10k" "powerlevel10k theme"

log "Installing .zshrc and .p10k.zsh"
install_dotfile "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
install_dotfile "$SCRIPT_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

log "Done."
if [ "${SHELL##*/}" != "zsh" ]; then
  echo "Note: your default shell isn't zsh. Run 'chsh -s \$(command -v zsh)' to make it the default."
fi
