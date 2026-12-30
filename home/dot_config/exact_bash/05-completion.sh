#! /bin/env bash
# Shell completion. Loaded after PATH so `command -v` sees installed tools.

# git completion: path varies with the Git distribution (mingw64 / ucrt64 / usr)
# if command -v "git" &>/dev/null; then
# 	for _git_completion in \
# 		"$(dirname "$(git --exec-path)")/../share/git/completion/git-completion.bash" \
# 		/mingw64/share/git/completion/git-completion.bash \
# 		/usr/share/git/completion/git-completion.bash \
# 		/c/Program\ Files/Git/ucrt64/share/git/completion/git-completion.bash; do
# 		if [ -f "$_git_completion" ]; then
# 			. "$_git_completion"
# 			break
# 		fi
# 	done
# 	unset _git_completion
# fi

if command -v carapace &>/dev/null; then
	# link: https://carapace-sh.github.io/carapace-bin/setup.html#bash
	# export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense' # optional
	export CARAPACE_BRIDGES='bash'

	_dotfiles_carapace_load() {
		[[ ${_DOTFILES_CARAPACE_LOADED:-0} == 1 ]] && return 0

		source <(carapace _carapace) || return 1
		_DOTFILES_CARAPACE_LOADED=1
	}

	_dotfiles_carapace_complete() {
		_dotfiles_carapace_load || return
		_carapace_completer_ble
	}

	# Load Carapace on the first completion request.
	# bashdefault preserves normal filename completion.
	complete -o bashdefault -D -F _dotfiles_carapace_complete
fi

# custom completions in ~/completions, only for commands that are installed
# if [ -d "$HOME/completions" ]; then
# 	for _completion_file in "$HOME"/completions/*.bash; do
# 		[ -f "$_completion_file" ] || continue
# 		_completion_cmd=$(basename "$_completion_file" .bash)
# 		if command -v "$_completion_cmd" &>/dev/null; then
# 			source "$_completion_file"
# 		fi
# 	done
# 	unset _completion_file _completion_cmd
# fi

# vscode shell integration
# if [ "$TERM_PROGRAM" = "vscode" ] && command -v "code" &>/dev/null; then
# 	. "$(code --locate-shell-integration-path bash)"
# fi

# pixi completions
if [ -d "$HOME/.pixi/completions/bash" ]; then
	for _pixi_completion in "$HOME"/.pixi/completions/bash/*; do
		[ -e "$_pixi_completion" ] && source "$_pixi_completion"
	done
	unset _pixi_completion
fi
