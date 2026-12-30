# p10k
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

zvm_after_init_commands+=('command -v fzf 1>/dev/null 2>/dev/null && source <(fzf --zsh)')
plugins=(
  fzf
  git
  history-substring-search
  z
  zsh-autosuggestions
  fast-syntax-highlighting
  zsh-vi-mode
)

source $ZSH/oh-my-zsh.sh

# p10k
fpath+=~/.zfunc
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# SSH connection editor
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR="vim"
else
  export EDITOR="nvim"
fi

export ZVM_VI_EDITOR=nvim
export GIT_EDITOR=nvim
export SVN_EDITOR=nvim

autoload -U compinit
compinit -i

# VI mode
bindkey -v
bindkey jj vi-cmd-mode

function command_exist() {
  cmd=$1
  command -v "$cmd" 1>/dev/null 2>/dev/null
}

# paths
for maybe in /usr/local/go/bin $HOME/go/bin/ /usr/local/zig/; do
  if [[ -d "$maybe" ]]; then
    export PATH=$PATH:"$maybe"
  fi
done

# Utils
# cargo
if [[ -d "$HOME/.cargo/bin" ]]; then
  export PATH=$PATH:$HOME/.cargo/bin:
fi

if [[ -e "$HOME/.cargo/env" ]]; then
  . "$HOME/.cargo/env"
fi

# direnv
command_exist direnv  && eval "$(direnv hook zsh)"

# pyenv
PYENV_ROOT="$HOME/.pyenv"
if [[ -d $PYENV_ROOT ]]; then
  export PYENV_ROOT="$PYENV_ROOT"
  [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init - zsh)"
fi

# zig
ZIG_ROOT="/usr/local/zig"
if [[ -d $ZIG_ROOT ]]; then
  export ZIG_ROOT=$ZIG_ROOT
  export PATH=$PATH:$ZIG_ROOT:
fi

# go
GOPATH="$HOME/go"
if [[ -d $GOPATH ]]; then
  export GOPATH=$GOPATH
  export PATH=$PATH:$GOPATH/bin:/usr/local/go/bin:
fi

# bun
BUN_INSTALL="$HOME/.bun"
if [[ -d $BUN_INSTALL ]]; then
  export BUN_INSTALL=$BUN_INSTALL
  export PATH=$PATH:$BUN_INSTALL/bin:
  [ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"
fi

# aliases
alias vim=nvim
if command_exist eza; then
  alias l='eza -lh --icons=auto'                                         # long list
  alias ls='eza -1 --icons=auto'                                         # short list
  alias ll='eza -lha --icons=auto --sort=name --group-directories-first' # long list all
  alias ld='eza -lhD --icons=auto'                                       # long list dirs
  alias lt='eza --icons=auto --tree'                                     # list folder as tree
fi

ZSHRC_LOCAL=$HOME/.zshrc.local
[[ -e $ZSHRC_LOCAL ]] && . "$ZSHRC_LOCAL"

omp() {
  local cwd=${PWD:A}
  local home=${HOME:A}

  # Safety check: refuse to mount $HOME, an ancestor of it, or /
  if [[ "$cwd" == "/" || "$cwd" == "$home" || "$home" == "$cwd"/* ]]; then
    echo "Refusing to run sandboxed omp directly in $PWD. cd into a project directory first." >&2
    return 1
  fi

  local real_omp
  real_omp=$(whence -p omp)
  if [[ -z "$real_omp" ]]; then
    echo "omp binary not found in PATH" >&2
    return 127
  fi

  mkdir -p "$HOME/.omp"

  local args=(
    --unshare-pid
    --die-with-parent
    --proc /proc
    --dev /dev
    --tmpfs /tmp
    --tmpfs "$HOME"
    --ro-bind /usr /usr
    --ro-bind /etc /etc
    --ro-bind-try /bin /bin
    --ro-bind-try /lib /lib
    --ro-bind-try /lib64 /lib64
    --ro-bind-try "$HOME/.local/bin" "$HOME/.local/bin"
    --ro-bind-try "$HOME/.bun" "$HOME/.bun"
    --ro-bind-try "$HOME/.cargo" "$HOME/.cargo"
    --ro-bind-try "$HOME/.nvm" "$HOME/.nvm"
    --bind "$HOME/.omp" "$HOME/.omp"
    --bind "$PWD" "$PWD"
    --chdir "$PWD"
    --clearenv
    --setenv PATH "$PATH"
    --setenv HOME "$HOME"
    --setenv TERM "$TERM"
    --setenv USER "$USER"
  )

  # Mount the resolved targets of symlinks in ~/.omp, never their parent directories
  local link target
  local -U extra_dirs=()
  for link in "$HOME/.omp" "$HOME/.omp"/**/*(@N); do
    [[ -L "$link" ]] || continue
    target=${link:A}
    [[ -e "$target" ]] || continue
    case "$target" in
      /|/usr|/usr/*|/etc|/etc/*|/bin|/bin/*|/lib|/lib/*|/lib64|/lib64/*|\
      /proc|/proc/*|/dev|/dev/*|/sys|/sys/*|/run|/run/*)
        continue
        ;;
    esac
    [[ "$home" == "$target" || "$home" == "$target"/* ]] && continue
    [[ "$target" == "$HOME/.omp" || "$target" == "$HOME/.omp"/* ]] && continue
    extra_dirs+=("$target")
  done

  for target in "${extra_dirs[@]}"; do
    args+=(--bind "$target" "$target")
  done

  # Pass through variables from OMP_PASSTHROUGH_ENV and OMP_PROJECT_ENV
  local -a incoming_env=()
  local -U env_vars=()
  if (( ${+OMP_PASSTHROUGH_ENV} )); then
    incoming_env+=("${OMP_PASSTHROUGH_ENV[@]}")
  fi
  if (( ${+OMP_PROJECT_ENV} )); then
    if [[ "${(t)OMP_PROJECT_ENV}" == *array* ]]; then
      incoming_env+=("${OMP_PROJECT_ENV[@]}")
    else
      incoming_env+=(${=OMP_PROJECT_ENV})
    fi
  fi
  env_vars=("${incoming_env[@]}")

  local var
  for var in "${env_vars[@]}"; do
    if [[ -n "${(P)var-}" ]]; then
      args+=(--setenv "$var" "${(P)var}")
    fi
  done

  bwrap "${args[@]}" "$real_omp" "$@"
}
