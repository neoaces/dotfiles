# Over ssh, use the "SSH" + user@host variant of the main config
if [[ -n $SSH_CONNECTION ]]; then
    mkdir -p ~/.cache
    sed -f ~/.config/starship-ssh.sed ~/.config/starship.toml > ~/.cache/starship-ssh.toml
    export STARSHIP_CONFIG=~/.cache/starship-ssh.toml
fi

# rtprio > 0 (pwsh login): shown as an RT pill in the prompt
case $(ulimit -r 2>/dev/null) in ''|0) unset STARSHIP_RTPRIO ;; *) export STARSHIP_RTPRIO=$(ulimit -r) ;; esac

# Cached starship init (delete ~/.starship-init.zsh after upgrading starship)
if (( $+commands[starship] )); then
    # -s: an empty cache (written while starship wasn't on PATH) is regenerated
    [[ -s ~/.starship-init.zsh ]] || starship init zsh --print-full-init > ~/.starship-init.zsh
    source ~/.starship-init.zsh
    source ~/.config/starship-fit.sh
fi

# conda: lazy-loaded on first use (eager `conda init` cost ~0.8s per shell)
conda() {
    unfunction conda
    __conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    elif [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
        . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
    else
        export PATH="/opt/homebrew/Caskroom/miniconda/base/bin:$PATH"
    fi
    unset __conda_setup
    conda "$@"
}

# Homebrew Python ahead of /usr/bin; libexec/bin adds unversioned python and pip
export PATH="/opt/homebrew/opt/python/libexec/bin:/opt/homebrew/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.pi/agent/bin:$PATH"
export EDITOR=hx VISUAL=hx
export PLANNOTATOR_ALLOWED_HOSTS=sdl0-robot-adam.tail6a1dd7.ts.net
alias acsh="clear; ssh -t anzlechavez@sdl0-robot-serpens 'tmux new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias adsh="clear; ssh -t neoaces@sdl0-robot-adam 'tmux new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias accsh="clear; ssh -t anzlechavez@sdl0-robot-serpens 'tmux -CC new -A -s rr -c ~/Development/chemdroid/real-robot'"
alias acssh="clear; ssh anzlechavez@sdl0-robot-serpens"
# Home PC; xterm-ghostty terminfo installed there via `infocmp -x xterm-ghostty | ssh neoaces@neowin tic -x -`
alias nwsh="clear; ssh -t neoaces@neowin"
# Tailscale SSH skips PAM, so hop to OpenSSH on localhost: rtprio 50 + memlock for dsh.sh
unalias pwsh pdsh 2>/dev/null
pwsh() { clear; ssh -t anzlechavez@sdl0-robot-serpens "ssh -t localhost 'cd ~/Development/chemdroid/real-robot/src/chemdroid_real_robot/powder_weighing && exec \$SHELL -l'"; }
pdsh() { clear; ssh -t neoaces@sdl0-robot-adam "ssh -t localhost 'cd ~/Development/chemdroid/real-robot/src/chemdroid_real_robot/powder_weighing && exec \$SHELL -l'"; }
alias zrc="source $ZDOTDIR/.zshrc"
alias sink="~/.config/dotfiles-sync.sh sync"
alias lynk="~/.config/dotfiles-sync.sh link"
alias srs="source $ZDOTDIR/.zshrc"
alias nzsh="nvim $ZDOTDIR/.zshrc"
alias brc="source $ZDOTDIR/.zshrc"
alias nbash="nvim ~/.config/bash/.bashrc"
alias cdvim=cdnv
alias nnvim=nnv
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
# Notify when a long command finishes: sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Directory aliases: cd<key> to cd, n<key> to open in nvim, pi<key> to start pi there
typeset -A alias_dirs=(
  rr  $HOME/Development/chemdroid/real-robot
  pw  $HOME/Development/chemdroid/real-robot/src/chemdroid_real_robot/powder_weighing
  dot $HOME/dotfiles
  ob  $HOME/dotfiles/obsidian-vault
  nv  $HOME/dotfiles/nvim
)
for key dir in ${(kv)alias_dirs}; do
  alias cd$key="cd $dir"
  alias n$key="nvim $dir"
  alias pi$key="(cd $dir && pi)"
done
alias cdot=cddot   # muscle memory
unset key dir

if (( $+commands[pbpaste] )); then
  alias psst="pbpaste"
elif (( $+commands[wl-paste] )); then
  alias psst="wl-paste"
else
  alias psst="xclip -selection clipboard -o"
fi
alias nv="nvim ."
alias aider-oss="/home/neoaces/Development/ai/aider.sh"   # aider + local gpt-oss:20b via Ollama
# Local LLMs: `llm` serves ~/.runai/models on :9931; `pim`/`pimm` run pi with ponytail + repo-map + OptMem on Mellum (32k / 64k)
llm() {
  llama serve --port 9931 --models-dir ~/.runai/models --models-max 1 \
    -c 65536 -ctk q8_0 -ctv q8_0 -np 1 -ngl 99 -fa on -b 2048 -ub 2048 \
    --cache-reuse 256 --ctx-checkpoints 32 --cache-ram 2048 "$@"
}
_pim_run() {
  local provider=$1; shift
  local p=~/.pi/agent/npm/node_modules/@dietrichgebert/ponytail
  local r=~/.pi/agent/git/github.com/PurpleMyst/pi-repo-map
  pi -ne -ns -e $p/pi-extension/index.js -e $r/index.ts --skill $p/skills \
    --append-system-prompt ~/.config/pi/optmem.md \
    --model $provider/mellum-2.1-12b-a2.5b-q4_k_m "$@"
}
pim()  { _pim_run llamacpp-32k "$@"; }
pimm() { _pim_run llamacpp "$@"; }
google() {
  local query="${*// /+}"
  open "https://www.google.com/search?q=${query}"
}

# Old dotfiles layout (repo at ~/dotfiles/config) — `sink` migrates it to ~/dotfiles
[ -d "$HOME/dotfiles/config/.git" ] && echo "dotfiles: old ~/dotfiles/config layout detected — run 'sink' to migrate to ~/dotfiles"

# Completion (dump kept out of the synced folder)
autoload -Uz compinit && compinit -d ~/.cache/zcompdump

# Powder colours for the line editor, completion, ls/grep and plugins — keep last
source $ZDOTDIR/powder.zsh

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# bun completions
[ -s "/Users/neoaces/.bun/_bun" ] && source "/Users/neoaces/.bun/_bun"

# pnpm
export PNPM_HOME='/Users/neoaces/Library/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
