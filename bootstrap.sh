#!/usr/bin/env bash
# Reproduce this setup on a fresh Ubuntu/Debian machine.
#   git clone <repo> ~/dotfiles && cd ~/dotfiles && ./bootstrap.sh
set -euo pipefail

echo "==> Installing system packages (apt)…"
sudo apt-get update
sudo apt-get install -y \
  zsh tmux stow git curl unzip build-essential \
  fzf eza fd-find ripgrep git-delta gh \
  neovim golang-go

echo "==> Installing Starship prompt (to ~/.local/bin)…"
mkdir -p "$HOME/.local/bin"
if ! command -v starship >/dev/null 2>&1; then
  curl -fsSL -o /tmp/starship.tar.gz \
    https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-gnu.tar.gz
  tar -xzf /tmp/starship.tar.gz -C "$HOME/.local/bin" starship && rm -f /tmp/starship.tar.gz
fi

echo "==> Installing JetBrainsMono Nerd Font…"
mkdir -p "$HOME/.local/share/fonts"
if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
  curl -fsSL -o /tmp/JBMono.zip \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  unzip -o -j /tmp/JBMono.zip "JetBrainsMonoNerdFont-*.ttf" -d "$HOME/.local/share/fonts/" >/dev/null
  rm -f /tmp/JBMono.zip && fc-cache -f >/dev/null 2>&1
fi

echo "==> Cloning zsh plugins…"
mkdir -p "$HOME/.config/zsh/plugins"
for repo in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting zsh-users/zsh-completions; do
  d="$HOME/.config/zsh/plugins/$(basename "$repo")"
  [ -d "$d" ] || git clone --depth 1 "https://github.com/$repo" "$d"
done

echo "==> Cloning tmux plugins (TPM + Catppuccin)…"
mkdir -p "$HOME/.config/tmux/plugins"
[ -d "$HOME/.config/tmux/plugins/tpm" ] || \
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"
[ -d "$HOME/.config/tmux/plugins/tmux" ] || \
  git clone --depth 1 --branch v2.1.3 https://github.com/catppuccin/tmux "$HOME/.config/tmux/plugins/tmux"

echo "==> Symlinking dotfiles with stow…"
cd "$(dirname "$0")"
stow --no-folding --target="$HOME" zsh starship alacritty nvim tmux git

echo "==> Bootstrapping Neovim (plugins, parsers, LSP/DAP)…"
nvim --headless "+Lazy! sync" +qa || true
nvim --headless "+TSUpdateSync" +qa || true
nvim --headless "+MasonInstall lua-language-server gopls delve" +qa || true

echo "==> Setting zsh as default shell…"
ZSH_BIN="$(command -v zsh)"
grep -qx "$ZSH_BIN" /etc/shells || echo "$ZSH_BIN" | sudo tee -a /etc/shells >/dev/null
sudo chsh -s "$ZSH_BIN" "$USER" || true

echo "==> Done. Log out/in (or open a new terminal) to land in your riced zsh."
