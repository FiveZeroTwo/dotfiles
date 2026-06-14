# ~/.zshrc — riced zsh (Starship + Catppuccin)

# ---- PATH ----------------------------------------------------------------
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# ---- History -------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # share history across sessions live
setopt HIST_IGNORE_ALL_DUPS   # drop older duplicate of a command
setopt HIST_IGNORE_SPACE      # leading-space commands stay out of history
setopt HIST_REDUCE_BLANKS
setopt INC_APPEND_HISTORY

# ---- Sane shell behaviour ------------------------------------------------
setopt AUTO_CD                # type a dir name to cd into it
setopt AUTO_PUSHD             # cd builds a directory stack
setopt PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS   # allow # comments in interactive shell
setopt CORRECT                # offer spelling correction for commands
unsetopt BEEP

# ---- Completion ----------------------------------------------------------
fpath=("$HOME/.config/zsh/plugins/zsh-completions/src" $fpath)
autoload -Uz compinit && compinit -d "$HOME/.cache/zcompdump"
zstyle ':completion:*' menu select                          # arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"     # colored matches
zstyle ':completion:*:descriptions' format '%F{cyan}%d%f'
setopt COMPLETE_IN_WORD

# ---- Keybindings (emacs-style line editing + handy extras) ---------------
bindkey -e
bindkey '^[[A' history-search-backward   # Up  = search history by prefix
bindkey '^[[B' history-search-forward     # Down
bindkey '^[[H' beginning-of-line          # Home
bindkey '^[[F' end-of-line                # End
bindkey '^[[3~' delete-char               # Delete
bindkey '^[[1;5C' forward-word            # Ctrl+Right
bindkey '^[[1;5D' backward-word           # Ctrl+Left

# ---- Aliases -------------------------------------------------------------
# eza replaces ls (icons need the Nerd Font; --git shows status per file)
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --git --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias grep='grep --color=auto'
# Neovim replaces vim/vi
alias vim='nvim'
alias vi='nvim'
export EDITOR='nvim'
export VISUAL='nvim'
alias ..='cd ..'
alias ...='cd ../..'
alias mkdir='mkdir -p'
alias df='df -h'
alias free='free -h'

# ---- Plugins (order matters: syntax-highlighting must load LAST) ---------
ZSH_PLUGINS="$HOME/.config/zsh/plugins"

# Autosuggestions: grey "ghost" completion from history (accept with → / End)
source "$ZSH_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'   # Catppuccin Mocha overlay0

# Syntax highlighting — colors valid commands green, bad ones red, as you type
source "$ZSH_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ---- Optional tools (load only if installed) -----------------------------
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v fzf    >/dev/null && source <(fzf --zsh) 2>/dev/null

# ---- Prompt: Starship (Catppuccin Mocha) ---------------------------------
eval "$(starship init zsh)"
