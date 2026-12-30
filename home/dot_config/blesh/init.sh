#! /bin/env bash
# ble.sh configuration for interactive Bash.
# This replaces the repository's former ~/.inputrc configuration.

# Keep Readline-compatible completion behavior from the old configuration.
builtin bind 'set completion-ignore-case on'
builtin bind 'set completion-map-case on'
builtin bind 'set show-all-if-unmodified on'
builtin bind 'set show-all-if-ambiguous on'
builtin bind 'set visible-stats on'
builtin bind 'set colored-stats on'
builtin bind 'set colored-completion-prefix on'
builtin bind 'set completion-prefix-display-length 3'
builtin bind 'set mark-directories on'
builtin bind 'set mark-symlinked-directories on'
builtin bind 'set keyseq-timeout 50'

# Equivalent ble.sh completion and editing options.
bleopt complete_menu_color=on
bleopt complete_menu_color_match=on
# Inline suggestions interfere with typing in Git Bash, but remain enabled elsewhere.
if [[ ${OSTYPE:-} == msys* || ${OSTYPE:-} == cygwin* ]]; then
  bleopt complete_auto_complete=
fi
# Keep completed commands compact while preserving the final input line.
bleopt prompt_ps1_transient=same-dir:trim

# Emit OSC 133 markers so Windows Terminal and VS Code can navigate commands.
# The markers are written directly to the terminal so ble.sh does not include
# them in prompt text or completion output.
if [[ -n ${WT_SESSION:-} || ${TERM_PROGRAM:-} == vscode ]]; then
  function _dotfiles_terminal_preexec {
    builtin printf '\e]133;C\a' > /dev/tty
  }

  function _dotfiles_terminal_postexec {
    local status=$?
    builtin printf '\e]133;D;%d\a' "$status" > /dev/tty
  }

  blehook PREEXEC+=_dotfiles_terminal_preexec
  blehook POSTEXEC+=_dotfiles_terminal_postexec
fi

# Calling `starship module` here starts a new Windows process for every prompt
# redraw (~80-100 ms per module). Use a static transient prompt by default; set
# DOTFILES_DYNAMIC_BLE_PROMPT=1 before Bash starts to retain the old behavior.
# OSC 133 A/B delimit the transient prompt for terminal command navigation.
# if [[ ${DOTFILES_DYNAMIC_BLE_PROMPT:-0} == 1 ]]; then
bleopt prompt_ps1_final='\e]133;A\a$(starship module character)\e]133;B\a'
bleopt prompt_rps1_final='$(starship module time)'
# else
#   bleopt prompt_ps1_final='\e]133;A\a❯ \e]133;B\a'
#   bleopt prompt_rps1_final=''
# fi

# Former `set bell-style none' from the old inputrc.
bleopt edit_vbell= edit_abell=0

# Activate Vim editing mode (keymap/vi.sh is loaded lazily at attach, so the
# vi-specific options are set in blerc/vim-load-hook below).
set -o vi

# Preserve the cursor shapes configured in the former inputrc for the
# Readline fallback directly; ble.sh applies the equivalent DECSCUSR codes in
# blerc/vim-load-hook below.
builtin bind 'set vi-ins-mode-string \1\e[6 q\2'
builtin bind 'set vi-cmd-mode-string \1\e[2 q\2'

function ble/widget/my/execute {
	ble/widget/accept-line
}

# Readable replacements for the old Readline macros.
function ble/widget/dotfiles/vi-sudo {
  ble/widget/beginning-of-line
  ble/widget/insert-string 'sudo '
}

function ble/widget/dotfiles/append-pipe {
  ble/widget/end-of-line
  ble/widget/insert-string ' | '
}

function ble/widget/dotfiles/append-grep {
  ble/widget/end-of-line
  ble/widget/insert-string ' | grep '
}

function ble/widget/dotfiles/append-less {
  ble/widget/end-of-line
  ble/widget/insert-string ' | less'
}

function ble/widget/dotfiles/append-background {
  ble/widget/end-of-line
  ble/widget/insert-string ' &'
}

function ble/widget/dotfiles/append-redirect {
  ble/widget/end-of-line
  ble/widget/insert-string ' > '
}

function ble/widget/dotfiles/comment-line {
  ble/widget/beginning-of-line
  ble/widget/insert-string '# '
}

# `undo' is not a ble.sh widget (the Readline name is unsupported); reproduce
# its behavior with the core undo API instead.
function ble/widget/dotfiles/undo {
  local arg
  ble-edit/content/get-arg 1
  ble-edit/undo/undo "$arg" || ble/widget/.bell 'no more older undo history'
}

function ble/widget/dotfiles/navi-search {
  # Save current line buffer and cursor position
  local input="$_ble_edit_str"
  local point="$_ble_edit_ind"

  # Run navi using the current input up to the cursor as the initial query
  local result
  if [[ -z "${input:0:point}" ]]; then
    result="$(navi --print </dev/tty)"
  else
    result="$(navi --print --query "${input:0:point}" </dev/tty)"
  fi

  # Replace the text before the cursor with the selected command
  if [[ -n "$result" ]]; then
    _ble_edit_str="${result}${input:point}"
    _ble_edit_ind=${#result}
  fi

  # Redraw the ble.sh prompt cleanly after exiting fzf/navi
  ble/textarea#invalidate
}

function blerc/vim-load-hook {
  # Show the vi mode indicator; these options are declared by keymap/vi.sh.
  bleopt prompt_vi_mode_indicator='\q{keymap:vi/mode-indicator}'
  bleopt keymap_vi_mode_show=1
  bleopt keymap_vi_mode_name_insert='(ins)'
  bleopt keymap_vi_mode_string_nmap='(cmd)'

  # Cursor shapes from the former inputrc (DECSCUSR: bar in insert, block in
  # normal mode).
  ble-bind -m vi_imap --cursor 6
  ble-bind -m vi_nmap --cursor 2

	# X to execute current command in normal mode
	ble-bind -m vi_nmap -f X my/execute

  # Normal-mode history and movement bindings.
  ble-bind -m vi_nmap -f 'k' history-search-backward
  ble-bind -m vi_nmap -f 'j' history-search-forward
  ble-bind -m vi_nmap -f 'K' history-substring-search-backward
  ble-bind -m vi_nmap -f 'J' history-substring-search-forward
  ble-bind -m vi_nmap -f 'C-r' history-isearch-backward
  ble-bind -m vi_nmap -f 'C-s' history-isearch-forward
  ble-bind -m vi_nmap -f 'H' beginning-of-line
  ble-bind -m vi_nmap -f 'L' end-of-line
  ble-bind -m vi_nmap -f 'C-l' clear-screen

  # Replacements for the old multi-key macros.
  ble-bind -m vi_nmap -f 's s' dotfiles/vi-sudo
  ble-bind -m vi_nmap -f ', p' dotfiles/append-pipe
  ble-bind -m vi_nmap -f ', g' dotfiles/append-grep
  ble-bind -m vi_nmap -f ', l' dotfiles/append-less
  ble-bind -m vi_nmap -f ', b' dotfiles/append-background
  ble-bind -m vi_nmap -f ', r' dotfiles/append-redirect
  ble-bind -m vi_nmap -f ', c' dotfiles/comment-line

  ble-bind -m vi_nmap -f ', h' history-expand-line
  ble-bind -m vi_nmap -f ', a' alias-expand-line
  ble-bind -m vi_nmap -f ', e' history-and-alias-expand-line
  ble-bind -m vi_nmap -f ', x' shell-expand-line

	ble-bind -m vi_nmap -f ', s' dotfiles/navi-search

  # Insert-mode movement, editing, history, and completion.
  ble-bind -m vi_imap -f 'C-a' beginning-of-line
  ble-bind -m vi_imap -f 'C-e' end-of-line
  ble-bind -m vi_imap -f 'C-b' backward-char
  ble-bind -m vi_imap -f 'C-f' forward-char
  ble-bind -m vi_imap -f 'M-b' backward-cword
  ble-bind -m vi_imap -f 'M-f' forward-cword
  ble-bind -m vi_imap -f 'C-w' kill-backward-uword
  ble-bind -m vi_imap -f 'C-u' kill-backward-line
  ble-bind -m vi_imap -f 'C-k' kill-line
  ble-bind -m vi_imap -f 'C-y' yank
  ble-bind -m vi_imap -f 'C-_' dotfiles/undo
  ble-bind -m vi_imap -f 'C-r' history-isearch-backward
  ble-bind -m vi_imap -f 'C-s' history-isearch-forward
  ble-bind -m vi_imap -f 'C-l' clear-screen
  ble-bind -m vi_imap -f 'C-n' menu-complete
  ble-bind -m vi_imap -f 'C-p' 'menu-complete backward'
  ble-bind -m vi_imap -f 'C-x C-e' edit-and-execute-command
  ble-bind -m vi_imap -f 'prior' history-search-backward
  ble-bind -m vi_imap -f 'next' history-search-forward
  ble-bind -m vi_imap -f 'up' history-search-backward
  ble-bind -m vi_imap -f 'down' history-search-forward
}
blehook/eval-after-load keymap_vi blerc/vim-load-hook
