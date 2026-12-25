#! /bin/env bash
# Prompt: starship when installed, otherwise a plain prompt.

# set variable identifying the chroot we work in (used in the fallback prompt)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(cat /etc/debian_chroot)
fi

if command -v "starship" &>/dev/null; then
	# `starship init bash` starts a Windows process and costs ~450 ms. Cache its
	# static Bash integration so new shells only source the generated script.
	_starship_bin=$(type -P starship)
	_starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship/init-bash.sh"
	_starship_cache_version='# dotfiles starship init cache v2'
	_starship_cache_valid=0

	if [ -r "$_starship_cache" ] && [ "$_starship_bin" -ot "$_starship_cache" ]; then
		IFS= read -r _starship_cache_header <"$_starship_cache"
		[ "$_starship_cache_header" = "$_starship_cache_version" ] && _starship_cache_valid=1
	fi

	if [ "$_starship_cache_valid" -eq 0 ]; then
		_starship_cache_dir=${_starship_cache%/*}
		_starship_tmp="$_starship_cache.$$"
		if mkdir -p -- "$_starship_cache_dir" && {
			printf '%s\n' "$_starship_cache_version"
			starship init bash --print-full-init
		} >"$_starship_tmp" && [ -s "$_starship_tmp" ]; then
			mv -f -- "$_starship_tmp" "$_starship_cache"
			_starship_cache_valid=1
		else
			rm -f -- "$_starship_tmp"
		fi
	fi

	if [ -r "$_starship_cache" ] && [ "$_starship_cache_valid" -eq 1 ]; then
		source -- "$_starship_cache"
	else
		# Fall back gracefully when the cache directory is not writable.
		eval "$(starship init bash)"
	fi

	unset _starship_bin _starship_cache _starship_cache_version _starship_cache_header _starship_cache_valid _starship_cache_dir _starship_tmp
else
	# uncomment for a colored prompt, if the terminal has the capability
	#force_color_prompt=yes

	case "$TERM" in
	xterm-color | *-256color) color_prompt=yes ;;
	esac

	if [ -n "$force_color_prompt" ]; then
		if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
			# We have color support; assume it's compliant with Ecma-48
			# (ISO/IEC-6429).
			color_prompt=yes
		else
			color_prompt=
		fi
	fi

	if [ "$color_prompt" = yes ]; then
		PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
	else
		PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
	fi
	unset color_prompt force_color_prompt

	# If this is an xterm set the title to user@host:dir
	case "$TERM" in
	xterm* | rxvt*)
		PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
		;;
	esac
fi
