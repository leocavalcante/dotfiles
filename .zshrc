
# HomeLab Mosh sessions do not inherit the GNOME display. Absent on LCPC.
[ -f "$HOME/.config/homelab/session-env.sh" ] && . "$HOME/.config/homelab/session-env.sh"

# ─── Environment Variables ───
export LANG="en_US.UTF-8"
export COLORTERM="truecolor"
export COMPOSE_BAKE="true"
export EDITOR="nvim"
export GIT_EDITOR="$EDITOR"
export KUBE_EDITOR="$EDITOR"
export SUDO_EDITOR="$EDITOR"
export XDG_CONFIG_HOME="$HOME/.config/"
if [[ -n "$TTY" ]]; then
  export GPG_TTY="$TTY"
fi

# PHP
export COMPOSER_PATH="$HOME/.config/composer"

# Go
export GOPATH="${GOPATH:-$HOME/go}"
export GOBIN="$GOPATH/bin"

# ─── PATH Configuration ───
path=(
  "$HOME/.local/bin"
  "$HOME/.config/composer/vendor/bin"
  "$HOME/go/bin"
  "$HOME/.bun/bin"
  $path
)
# rustup proxies must win over ~/.local/bin (which pins rustc/cargo to 1.79.0)
path=("$HOME/.cargo/bin" ${path:#"$HOME/.cargo/bin"})

# ─── Aliases ───
alias cl="clear"
alias gd="git diff-all"
# glow does not expand ~ or $HOME in glow.yml, so pass the GitHub Dark style here.
alias glow="glow --style ~/.config/glow/github-dark.json"
alias k="kubectl"
# K9s under tmux-256color paints #282828 as 256-color #262626. TERM=xterm-256color
# keeps truecolor, so its background matches Alacritty.
alias k9s="TERM=xterm-256color k9s"
alias kns="kubens"
alias ktx="kubectx"
alias lg="lazygit"
alias ldo="lazydocker"
alias pip="pip3"
alias python="python3"
alias stk="starship toggle kubernetes"
alias cdx="codex --yolo --model gpt-5.6-luna -c model_reasoning_effort=max"
alias cdxe="codex exec --yolo --model gpt-5.6-luna -c model_reasoning_effort=max"
alias co="copilot --yolo"

# ─── Tool Initialization (Eager) ───
# Starship is initialized after zsh-vi-mode via zvm_after_init_commands
# to avoid recursive zle-keymap-select conflicts.
if (( $+commands[starship] )); then
  # Starship probes Git's config on each repo prompt; bypass Apple's slow shim.
  if [[ "$OSTYPE" == darwin* && "${commands[git]}" == /usr/bin/git ]]; then
    if _starship_developer_dir=$(/usr/bin/xcode-select -p 2>/dev/null); then
      _starship_git_core="$_starship_developer_dir/usr/libexec/git-core"
      [[ -x "$_starship_git_core/git" ]] && path=("$_starship_git_core" $path)
    fi
    unset _starship_developer_dir _starship_git_core
  fi
  unset STARSHIP_PROMPT_HOST
  if [[ -n "$SSH_CONNECTION" ]]; then
    export STARSHIP_PROMPT_HOST="${HOST%%.*}"
    [[ "$STARSHIP_PROMPT_HOST" == ubuntu ]] && STARSHIP_PROMPT_HOST=homelab
  fi
  zvm_after_init_commands+=('eval "$(starship init zsh)"')
fi

# ─── Lazy-loaded Tools ───

# Lazy-load zoxide (z and zi commands).
# Call its functions directly: new aliases cannot expand in an already parsed function.
if (( $+commands[zoxide] )); then
  z() {
    unfunction z zi 2>/dev/null
    eval "$(zoxide init zsh)"
    __zoxide_z "$@"
  }
  zi() {
    unfunction z zi 2>/dev/null
    eval "$(zoxide init zsh)"
    __zoxide_zi "$@"
  }
fi

# Lazy-load goose terminal initialization
if (( $+commands[goose] )); then
  goose() {
    unfunction goose
    eval "$(command goose term init zsh)"
    command goose "$@"
  }
fi

# Lazy-load opencode completion
if (( $+commands[opencode] )); then
  _opencode_load_completion() {
    unfunction _opencode_load_completion
    eval "$(command opencode completion zsh)"
  }
  compctl -K _opencode_load_completion opencode
fi

# Lazy-load direnv
if (( $+commands[direnv] )); then
  _direnv_hook() {
    unfunction _direnv_hook
    eval "$(direnv hook zsh)"
    _direnv_hook
  }
  typeset -ag precmd_functions
  precmd_functions+=(_direnv_hook)
fi

# ─── zsh-vi-mode Configuration ───
ZVM_VI_INSERT_ESCAPE_BINDKEY='^['

# Android's regcomp rejects the `\a` escape in the plugin's zvm_cursor_style
# regex, so every accepted command line prints a compile error. PCRE accepts
# the pattern, and local_options keeps the option from leaking out.
if [[ -n "$TERMUX_VERSION" ]] && zmodload zsh/pcre 2>/dev/null; then
  _zvm_pcre_cursor_style() {
    functions -c zvm_cursor_style zvm_cursor_style_posix_re || return
    zvm_cursor_style() {
      setopt local_options re_match_pcre
      zvm_cursor_style_posix_re "$@"
    }
  }
  zvm_after_init_commands+=('_zvm_pcre_cursor_style')
fi

# ─── Antigen Plugin Manager ───
# A remote shell must not stop on Oh My Zsh's update prompt.
zstyle ':omz:update' mode disabled
DISABLE_AUTO_UPDATE=true
DISABLE_UPDATE_PROMPT=true
ANTIGEN="$HOME/antigen.zsh"
ANTIGEN_VERSION="v2.2.3"
ANTIGEN_SHA256="3d0261e1f00decf59b04555ef5696cb7008b924b92d8d82fd70914121c1eb7ae"
# Reuse Antigen compdump; full compinit is slow under proot.
ANTIGEN_COMPINIT_OPTS=(-C -i)
if [[ ! -f "$ANTIGEN" ]]; then
  local tmp_antigen="${TMPDIR:-/tmp}/antigen_$$.zsh"
  curl -sSL "https://raw.githubusercontent.com/zsh-users/antigen/${ANTIGEN_VERSION}/bin/antigen.zsh" -o "$tmp_antigen"
  local actual_sha256="$(sha256sum "$tmp_antigen" 2>/dev/null || shasum -a 256 "$tmp_antigen" | cut -d' ' -f1)"
  if [[ "$actual_sha256" == "$ANTIGEN_SHA256"* ]]; then
    mv "$tmp_antigen" "$ANTIGEN"
  else
    echo "Antigen checksum mismatch! Expected: $ANTIGEN_SHA256, Got: $actual_sha256" >&2
    rm -f "$tmp_antigen"
  fi
fi
if [[ -f "$ANTIGEN" ]]; then
  # Skip OMZ's unconditional compinit; we run it ourselves with caching below
  skip_global_compinit=1
  source "$ANTIGEN"
  antigen use oh-my-zsh
  antigen bundle git
  antigen bundle jeffreytse/zsh-vi-mode
  antigen bundle tmux
  antigen bundle zsh-users/zsh-autosuggestions
  antigen bundle zsh-users/zsh-completions
  antigen bundle zsh-users/zsh-history-substring-search
  antigen bundle zdharma-continuum/fast-syntax-highlighting
  antigen apply
  # Run compinit only if the dump is older than 24 hours
  autoload -Uz compinit
  local _zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
  if [[ -n $_zcompdump(#qN.mh+24) ]]; then
    compinit -d "$_zcompdump"
    touch "$_zcompdump"
  else
    compinit -C -d "$_zcompdump"
  fi
fi

# Keep these after Oh My Zsh, which defines its own l and ll aliases.
alias l="eza --all --icons --git"
alias ll="eza --long --all --icons --git"

# Machine-local overrides. This file is not in the public dotfiles repo.
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
