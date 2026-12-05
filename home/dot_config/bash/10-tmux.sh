#! /bin/env bash
# tmux

if command -v "tmux" &>/dev/null; then
	alias t="tmux"
	alias ta="tmux attach"
	alias tt="tmux attach -t"

	# use `t ls` instead
	# alias tls="tmux list-sessions"

	alias tn="tmux new -As"

	alias tk="tmux kill-session -t"
	alias tkill="tmux kill-server"
	alias tmv="tmux move-window -s -t"
	alias tlsk="tmux list-keys -N"

	# [ -n "$SSH_CONNECTION" ] && [ -z "$TMUX" ] && tmux new -A -s main
fi
