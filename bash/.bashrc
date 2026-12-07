# Synced bashrc (~/.config/bash/.bashrc). ~/.bashrc just sources this file.
# Kept in step with ~/.config/zsh/.zshrc — same aliases, bash syntax.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

BASHRC_FILE="${BASH_SOURCE[0]}"

# --- Stock Ubuntu defaults ---------------------------------------------------
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s checkwinsize

[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# --- Prompt ------------------------------------------------------------------
# rtprio > 0 (pwsh login): shown as an RT pill in the prompt
case $(ulimit -r 2>/dev/null) in ''|0) unset STARSHIP_RTPRIO ;; *) export STARSHIP_RTPRIO=$(ulimit -r) ;; esac
if command -v starship >/dev/null 2>&1; then
    # Over ssh, use the "SSH" + user@host variant of the main config
    if [ -n "$SSH_CONNECTION" ]; then
        mkdir -p ~/.cache
        sed -f ~/.config/starship-ssh.sed ~/.config/starship.toml > ~/.cache/starship-ssh.toml
        export STARSHIP_CONFIG=~/.cache/starship-ssh.toml
    fi
    eval "$(starship init bash)"
    source ~/.config/starship-fit.sh
else
    PS1='\u@\h:\w\$ '
fi

# --- conda: lazy-loaded on first use (same idea as the zshrc) -----------------
for __conda_base in /opt/homebrew/Caskroom/miniconda/base "$HOME/miniconda3" "$HOME/anaconda3" /opt/conda; do
    if [ -x "$__conda_base/bin/conda" ]; then
        CONDA_BASE="$__conda_base"
        conda() {
            unset -f conda
            __conda_setup="$("$CONDA_BASE/bin/conda" 'shell.bash' 'hook' 2> /dev/null)"
            if [ $? -eq 0 ]; then
                eval "$__conda_setup"
            elif [ -f "$CONDA_BASE/etc/profile.d/conda.sh" ]; then
                . "$CONDA_BASE/etc/profile.d/conda.sh"
            else
                export PATH="$CONDA_BASE/bin:$PATH"
            fi
            unset __conda_setup
            conda "$@"
        }
        break
    fi
done
unset __conda_base

# --- PATH --------------------------------------------------------------------
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.pi/agent/bin:$PATH"
export EDITOR=hx VISUAL=hx
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# --- Aliases (mirrors zshrc) -------------------------------------------------
alias acsh="clear; ssh -t anzlechavez@sdl0-robot-serpens 'tmux new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias adsh="clear; ssh -t neoaces@sdl0-robot-adam 'tmux new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias accsh="clear; ssh -t anzlechavez@sdl0-robot-serpens 'tmux -CC new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias acssh="clear; ssh anzlechavez@sdl0-robot-serpens"
# Tailscale SSH skips PAM, so hop to OpenSSH on localhost: rtprio 50 + memlock for dsh.sh
unalias pwsh pdsh 2>/dev/null
pwsh() { clear; ssh -t anzlechavez@sdl0-robot-serpens "ssh -t localhost 'cd ~/Development/chemdroid/real-robot && exec \$SHELL -l'"; }
pdsh() { clear; ssh -t neoaces@sdl0-robot-adam "ssh -t localhost 'cd ~/Development/chemdroid/real-robot && exec \$SHELL -l'"; }
alias cdrr="cd ~/Development/chemdroid/real-robot"
alias cdpw="cd ~/Development/chemdroid/real-robot/src/chemdroid_real_robot/powder_weighing"
alias nrr="nvim ~/Development/chemdroid/real-robot"
alias zrc="source $BASHRC_FILE"         # in bash, reloads this bashrc
alias srs="source $BASHRC_FILE"
alias brc="source $BASHRC_FILE"
alias nzsh="nvim ~/.config/zsh/.zshrc"
alias nbash="nvim $BASHRC_FILE"
alias sink="~/.config/dotfiles-sync.sh sync"
alias lynk="~/.config/dotfiles-sync.sh link"
alias cdot="cd ~/dotfiles"
alias ndot="nvim ~/dotfiles"
alias cdvim="cd ~/dotfiles/nvim"
alias nnvim="nvim ~/dotfiles/nvim"
alias nv="nvim ."
# pi<key> starts pi in that dir (matches zsh alias_dirs)
alias pirr="(cd ~/Development/chemdroid/real-robot && pi)"
alias pipw="(cd ~/Development/chemdroid/real-robot/src/chemdroid_real_robot/powder_weighing && pi)"
alias pidot="(cd ~/dotfiles && pi)"
alias piob="(cd ~/dotfiles/obsidian-vault && pi)"
alias pinv="(cd ~/dotfiles/nvim && pi)"
alias aider-oss="/home/neoaces/Development/ai/aider.sh"   # aider + local gpt-oss:20b via Ollama

# pbpaste / open are macOS-only; fall back to Linux equivalents
if command -v pbpaste >/dev/null 2>&1; then
    alias psst="pbpaste"
elif command -v wl-paste >/dev/null 2>&1; then
    alias psst="wl-paste"
else
    alias psst="xclip -selection clipboard -o"
fi

google() {
    local query="${*// /+}"
    if command -v open >/dev/null 2>&1 && [[ "$OSTYPE" == darwin* ]]; then
        open "https://www.google.com/search?q=${query}"
    else
        xdg-open "https://www.google.com/search?q=${query}" >/dev/null 2>&1
    fi
}

# Old dotfiles layout (repo at ~/dotfiles/config) — `sink` migrates it to ~/dotfiles
[ -d "$HOME/dotfiles/config/.git" ] && echo "dotfiles: old ~/dotfiles/config layout detected — run 'sink' to migrate to ~/dotfiles"

export PLANNOTATOR_ALLOWED_HOSTS=sdl0-robot-adam.tail6a1dd7.ts.net
