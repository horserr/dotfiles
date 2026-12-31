#!/bin/sh

if ! command -v sshd >/dev/null 2>&1; then
	exit 0
fi

mkdir -p ~/.config/sshd ~/.local/state/sshd

if [ ! -f ~/.config/sshd/ssh_host_ed25519_key ]; then
	ssh-keygen -t ed25519 -f ~/.config/sshd/ssh_host_ed25519_key -N ''
fi
