#! /bin/env bash
# Aliases only, grouped by topic.
# Functions live in functions.sh; chezmoi helpers in chezmoi.sh.
# tip: use the `alias` command to print all aliases.

alias bash-profile='BASH_PROFILE=1 bash -ic exit'

# --- shell ------------------------------------------------------------------
alias which='type -a'

alias reload='source ~/.bashrc'

# unset variable
alias unsetv='unset -v'
# unset function
alias unsetf='unset -f'
# unset alias
alias unseta='unalias'

# unset remove the envvironment variable, while reset degrade its scope to local variable
alias env-reset='export -n'

# fix user group mismatch when returning from a rooted container
alias remap-user='sudo chown -R $(id -u):$(id -g) .'
alias edit-token='$EDITOR $TOKEN_FILE'
alias cd-dotfiles='cd $DOTFILES'

# --- viewing ----------------------------------------------------------------
alias v='less -RFX'
alias umasks='umask -S'
alias vpath='printf "%s\n" ${PATH//:/ } | v'
alias valias='alias | v'
alias vbind='bind -p | v'

# tail with follow
# e.g. tailf <file> | grep "ERROR"
alias tailf='tail -f'

# Add an "alert" alias for long running commands. Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# --- editor / pager ---------------------------------------------------------
command -v "vim" &>/dev/null && alias vi='vim'

if command -v "bat" &>/dev/null; then
	alias c='bat'
elif command -v "batcat" &>/dev/null; then
	alias c='batcat'
else
	alias c='cat'
fi

command -v "tldr" &>/dev/null && alias m='tldr'

# --- proxy ------------------------------------------------------------------
alias setproxy='export http_proxy=http://127.0.0.1:9999 https_proxy=http://127.0.0.1:9999 HTTP_PROXY=http://127.0.0.1:9999 HTTPS_PROXY=http://127.0.0.1:9999 all_proxy=http://127.0.0.1:9999 ALL_PROXY=http://127.0.0.1:9999'
alias unsetproxy='unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY'

# --- listing ----------------------------------------------------------------
# enable color support of ls
if [ -x /usr/bin/dircolors ]; then
	test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
	alias grep='grep --color=auto'
	alias fgrep='fgrep --color=auto'
	alias egrep='egrep --color=auto'
fi

# Modern directory listing with eza
if command -v eza >/dev/null 2>&1; then
	# Shared options
	_EZA_ICONS="--icons=auto"
	_EZA_GIT="--git"
	_EZA_SIZE="--total-size"
	_EZA_GROUP="--group-directories-first"

	# Basic listing
	alias ls='eza --icons=auto'
	alias la='eza -a --icons=auto'

	# Long listing
	alias ll='eza -lg --git --total-size --group-directories-first --icons=auto'
	alias lla='eza -lag --git --total-size --group-directories-first --icons=auto'

	# Directories only
	alias lsd='eza -D --icons=auto'
	alias lld='eza -lD --git --sort=size --total-size --icons=auto'

	# Current directory information
	alias ls.='eza -ld --git --total-size --icons=auto .'
	alias ll.='eza -ld --git --total-size --icons=auto .'

	# Tree views
	alias lt='eza --tree --level=2 --icons=auto'
	alias llt='eza --tree --level=2 -l --sort=size --total-size --icons=auto'
	alias lT='eza --tree --icons=auto'

	# Hidden files and directories
	alias lah='eza -lah --total-size --git --icons=auto'

	# Sorting
	alias ltime='eza -l --sort=modified --icons=auto'
	alias lsize='eza -l --sort=size --total-size --icons=auto'
else
	# GNU/Linux fallback
	alias ls='ls --color=auto'
	alias ll='ls -alF'
	alias la='ls -A'
	alias l='ls -CF'
fi

# --- network ----------------------------------------------------------------
if command -v "curl" &>/dev/null; then
	alias connection='curl -I google.com'
	alias cipinfo='curl ipinfo.io'
	alias cifconfig='curl -4 ifconfig.me'
	alias curlx='curl -x http://127.0.0.1:9999'
fi

# --- tools ------------------------------------------------------------------
if command -v "git" &>/dev/null; then
	alias g='git'
fi

if command -v cc-proxy &>/dev/null; then
	cc-proxy() {
		(setproxy && command cc-proxy "$@")
	}
fi

if command -v "docker" &>/dev/null; then
	alias dockerp='docker run --rm -it --privileged -v /:/host'

	# e.g. dockerc compose up
	alias dockerc='docker --context'
fi

if command -v "lazydocker" &>/dev/null; then
	alias lazydocker='DOCKER_HOST=$(docker context inspect --format "{{.Endpoints.docker.Host}}") lazydocker'
fi

if command -v "tssh" &>/dev/null; then
	alias tscp='scp -S tssh'
	alias tsftp='sftp -S tssh'
fi

if command -v "btm" &>/dev/null; then
	alias top='btm'
fi

if command -v "supervisorctl" &>/dev/null; then
	alias svc='supervisorctl -c ~/.config/supervisor/supervisord.conf'
fi

if command -v "supervisord" &>/dev/null; then
	svcd() {
		mkdir -p "$HOME/.local/state/supervisor" || return
		supervisord -c "$HOME/.config/supervisor/supervisord.conf" "$@"
	}
fi

if [[ "$TERM_PROGRAM" == "vscode" ]]; then
	alias coder='code -r'
fi

# duf: Modern replacement for df
if command -v duf >/dev/null 2>&1; then
	alias df='duf'
	alias dfi='duf --inodes'
else
	alias df='df -h'
	alias dfi='df -ih'
fi

# dust: Modern replacement for du
if command -v dust >/dev/null 2>&1; then
	alias du='dust --ignore-hidden'
	alias dud='dust --ignore-hidden -d'
	alias dui='du -i --max-depth=1'
	alias dutop='du -F -n 10'
else
	alias du='du -h'
	alias dud='du -h --max-depth=1'
	alias dui='du -i --max-depth=1'
	# Find largest files (top 10)
	alias dutop='find . -type f -printf "%s %p\n" | sort -rn | head -10'
fi

# Check current directory size
alias du.='/bin/du -sh .'
