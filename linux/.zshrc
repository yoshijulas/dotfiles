# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="random"
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git poetry)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# Already done in arch???
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
#
#load cargo 
export PATH="$HOME/.cargo/bin:$PATH"

# Example aliases
alias zshconfig="nvim ~/.zshrc"
alias ohmyzsh="nvim ~/.oh-my-zsh"

# Set vi keybind
# bindkey -v

# binds/alias
alias la="eza --icons=always -l --all --color=always $1"
alias ls="eza --icons=always --color=always $1"
alias cat="bat $1"
alias tree="eza --tree --icons"
alias grep="rg --color=auto $1"

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Set default editor as nvim
export EDITOR=nvim

# pnpm
export PNPM_HOME="/home/yoshi/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Yazi shell wrapper
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
# End of yazi shell wrapper

# Ni with bun
export PATH="/home/yoshi/.bun/bin:$PATH"
# End of Ni with bun

# Zoxide init
eval "$(zoxide init zsh)"
# End of Zoxide init

# Mise (Dev Manager)
eval "$(mise activate zsh)"
# End Mise

# Starship
eval "$(starship init zsh)"
# End Starship

# Shortcuts for umounting
alias u-seagate='systemd-mount --unmount /media/seagate'
alias u-adata='systemd-mount --unmount /media/adata'
# End of shortcuts for umounting

# Add local bin to path
export PATH="$HOME/.local/bin:$PATH"
# End of adding local bin to path

# Fix for java?
export _JAVA_AWT_WM_NONREPARENTING=1
# End

# Fix dolphin not having open with
export XDG_MENU_PREFIX=arch-
# also maybe this is needed kbuildsycoca6 --noincremental
# End

# Pacdiff with nvim
alias pacdiff='DIFFPROG="nvim -d" pacdiff -s'
# end

# Custom Nvim settings
alias lazyvim="NVIM_APPNAME=lazyvim nvim"
alias astronvim="NVIM_APPNAME=astronvim nvim"
# alias cleannvim="NVIM_APPNAME=cleannvim nvim"
# end

# Display compiling shader globally with proton
export DXVK_HUD=compiler
# end

# set SCCACHE_BASEDIR
export SCCACHE_BASEDIR="$HOME"
# end

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)
export FZF_DEFAULT_COMMAND="fd --follow --hidden --exclude .git --exclude dosdevices --exclude drive_c --exclude compatdata --exclude pfx --exclude proc --exclude sys --exclude dev --color=always"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude dosdevices --exclude drive_c --exclude compatdata --exclude pfx --exclude proc --exclude sys --exclude dev --color=always'
export FZF_CTRL_T_COMMAND="fd --type file --follow --hidden --exclude .git --exclude dosdevices --exclude drive_c --exclude compatdata --exclude pfx --exclude proc --exclude sys --exclude dev --color=always"
export FZF_DEFAULT_OPTS="--ansi --walker-skip=.git,dosdevices,drive_c,compatdata,pfx,proc,sys,dev"
# end

# Set up jj autocompletion
source <(COMPLETE=zsh jj)
# end

#AI 
# secrets live outside the repo in ~/.zsh_secrets (never committed)
[ -f "$HOME/.zsh_secrets" ] && source "$HOME/.zsh_secrets"
# end

. "$HOME/.local/bin/env"

# dcg: warn if hook was silently removed from Claude Code settings
if command -v dcg &>/dev/null && command -v jq &>/dev/null; then
  (
    dcg_claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
    case "$dcg_claude_dir" in
      "~") dcg_claude_dir="$HOME" ;;
      "~/"*) dcg_claude_dir="$HOME/${dcg_claude_dir#"~/"}" ;;
    esac
    case "$dcg_claude_dir" in
      /*) ;;
      *) dcg_claude_dir="$PWD/$dcg_claude_dir" ;;
    esac
    dcg_claude_settings="${dcg_claude_dir%/}/settings.json"
    if { [ -n "${CLAUDE_CONFIG_DIR:-}" ] || [ -f "$dcg_claude_settings" ]; } && \
       { [ ! -f "$dcg_claude_settings" ] || \
         ! jq -e '.hooks.PreToolUse[]? | select(.hooks[]?.command | test("dcg\"?$"))' \
           "$dcg_claude_settings" &>/dev/null; }; then
      printf '\033[1;33m[dcg] Hook missing from %s — run: dcg install\033[0m\n' "$dcg_claude_settings"
    fi
  )
fi

# add dotnet to path
export PATH="$HOME/.dotnet/tools:$PATH"
# end
