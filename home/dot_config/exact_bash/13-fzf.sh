#! /bin/env bash
if command -v "fzf" &>/dev/null; then
	fkill() {
		ps -ef | sed 1d | fzf -m | awk '{print $2}' | xargs -r kill -${1:-9}
	}
fi
