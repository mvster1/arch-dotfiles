export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="/tmp/cache-$(id -u)"

setopt hist_ignore_dups share_history
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=5000
SAVEHIST=5000

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"
# ZSH_THEME="bira"

plugins=(git)

source $ZSH/oh-my-zsh.sh

alias x="exec startx"
alias vi=nvim
alias v=nvim
alias vim=nvim
alias spotify=spotatui
alias getcover="python /home/f9c6d9/vault/projects/py-cover-fetcher/main.py"

export PATH="$HOME/.local/bin:$PATH"

# copy a file's contents to the clipboard: copy <filename>
alias copy="xclip -selection clipboard -in"

alias uptime="fastfetch | grep 'Uptime'"

# copy a file's full path to the clipboard: cppath <filename>
cppath() {
	[[ -e $1 ]] || { print -u2 "cppath: no such file: $1"; return 1; }
	print -rn -- ${1:a} | xclip -selection clipboard
}

free -h

# Open Claude Code in a project folder (avoids home-folder trust prompt)
alias claude="cd ~/projects/scratch && ~/.local/bin/claude"
