# tmux

if command -v "tmux" &>/dev/null; then
	alias t="tmux"
	alias ta="tmux attach"
	alias tt="tmux attach -t"
	alias tls="tmux list-sessions"
	alias tk="tmux kill-session -t"
	alias tkill="tmux kill-server"
	alias tmv="tmux move-window -s -t"
	alias tlsk="tmux list-keys -N"
fi
