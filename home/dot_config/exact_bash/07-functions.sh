#! /bin/env bash
# General-purpose shell functions.
# Tool-specific helpers live next to their tool (chezmoi.sh, windows/ssh.sh, ...).

# remove all files and folders under a directory (default: current directory)
rm.() {
	local target_dir="${1:-.}"

	if [ ! -d "$target_dir" ]; then
		echo "Error: '$target_dir' is not a dir!" >&2
		return 1
	fi

	# delete the contents only, never the directory itself
	echo "removing: $(realpath "$target_dir") "
	find "$target_dir" -mindepth 1 -delete
}

# yazi: quit and cd to the directory yazi was browsing
if command -v "yazi" &>/dev/null; then
	y() {
		local tmp cwd
		tmp=$(mktemp -t "yazi-cwd.XXXXXX") || return 1
		command yazi "$@" --cwd-file="$tmp"
		IFS= read -r -d '' cwd <"$tmp"
		rm -f -- "$tmp"

		if [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && [ -d "$cwd" ]; then
			builtin cd -- "$cwd" || return 1
		fi
	}
fi

display() {
	case "$1" in
	-h | --help | help)
		cat <<'EOF'
Usage: display [OPTION | NUMBER]

Manage the X11 DISPLAY environment variable for the current shell session.

Arguments:
  (empty)           Set DISPLAY to the default (:1)
  <NUMBER>          Set DISPLAY to :<NUMBER> (e.g., 'display 2' or 'display :2')
  off, unset, none  Unset the DISPLAY variable completely
  status, show, get Show the current value of DISPLAY
  list, ls          List active X11 display sockets in /tmp/.X11-unix/
  -h, --help, help  Show this help message
EOF
		;;
	off | unset | none)
		unset DISPLAY
		echo "DISPLAY unset"
		;;
	status | show | get)
		if [ -n "$DISPLAY" ]; then
			echo "DISPLAY is currently $DISPLAY"
		else
			echo "DISPLAY is unset"
		fi
		;;
	list | ls)
		local sockets
		sockets=$(ls -1 /tmp/.X11-unix/ 2>/dev/null | sed 's/^X/:/')
		if [ -n "$sockets" ]; then
			echo "$sockets"
		else
			echo "No active X11 sockets"
		fi
		;;
	"")
		export DISPLAY=":1"
		echo "DISPLAY set to $DISPLAY"
		;;
	*)
		local num="${1#:}"
		export DISPLAY=":$num"
		echo "DISPLAY set to $DISPLAY"
		;;
	esac
}

_display_complete() {
	local cur="${COMP_WORDS[COMP_CWORD]}"
	if [[ $COMP_CWORD -eq 1 ]]; then
		local active_displays=""
		if [[ -d /tmp/.X11-unix ]]; then
			active_displays=$(find /tmp/.X11-unix -maxdepth 1 -type s -name 'X*' -printf '%f\n' 2>/dev/null | sed 's/^X//')
		fi
		local opts="off status list help $active_displays"
		COMPREPLY=($(compgen -W "$opts" -- "$cur"))
	fi
}

complete -F _display_complete display

test-colors() {
	local colors=(
		"30:terminal.ansiBlack"
		"31:terminal.ansiRed"
		"32:terminal.ansiGreen"
		"33:terminal.ansiYellow"
		"34:terminal.ansiBlue"
		"35:terminal.ansiMagenta"
		"36:terminal.ansiCyan"
		"37:terminal.ansiWhite"
		"90:terminal.ansiBrightBlack"
		"91:terminal.ansiBrightRed"
		"92:terminal.ansiBrightGreen"
		"93:terminal.ansiBrightYellow"
		"94:terminal.ansiBrightBlue"
		"95:terminal.ansiBrightMagenta"
		"96:terminal.ansiBrightCyan"
		"97:terminal.ansiBrightWhite"
	)

	printf "\n=== 1. Standard & Bright ANSI Colors (16-Color) ===\n"
	printf "%-28s %-16s %-16s %-16s %s\n" "VS Code Setting" "Normal" "Bold" "Dim" "Block"
	printf "%-28s %-16s %-16s %-16s %s\n" "----------------------------" "--------------" "--------------" "--------------" "--------"

	for entry in "${colors[@]}"; do
		local code="${entry%%:*}"
		local name="${entry#*:}"
		local bg=$((code + 10))
		printf "%-28s \e[${code}m%-16s\e[0m \e[1;${code}m%-16s\e[0m \e[2;${code}m%-16s\e[0m \e[${bg}m        \e[0m\n" \
			"$name" "Normal ($code)" "Bold ($code)" "Dim ($code)"
	done

	printf "%-28s %-16s \e[1m%-16s\e[0m \e[2m%-16s\e[0m\n" \
		"terminal.foreground" "Default" "Bold Default" "Dim Default"

	printf "\n=== 2. 256-Color Palette ===\n"
	for i in {0..255}; do
		printf "\e[48;5;${i}m  \e[0m"
		if (((i + 1) % 32 == 0)); then
			printf "\n"
		fi
	done

	printf "\n=== 3. 24-Bit TrueColor (RGB Smooth Gradient) ===\n"
	local cols=64
	for ((i = 0; i < cols; i++)); do
		local r=$((255 - (i * 255 / cols)))
		local g=$((i * 510 / cols))
		local b=$((i * 255 / cols))
		((g > 255)) && g=$((510 - g))
		printf "\e[48;2;${r};${g};${b}m \e[0m"
	done
	printf "\n\n"
}
