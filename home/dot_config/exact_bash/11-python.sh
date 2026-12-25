#! /bin/env bash
if command -v "python3" &>/dev/null; then
	alias py='python3'

	# https://docs.python.org/3/using/cmdline.html#cmdoption-m
	alias pym='py -m'

	# isolation: https://docs.python.org/3/using/cmdline.html#cmdoption-I
	alias pyi='py -I'
fi
