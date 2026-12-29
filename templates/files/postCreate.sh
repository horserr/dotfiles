#!/bin/bash
set -euo pipefail

# installation script reference: https://www.chezmoi.io/install/#one-line-binary-install

LOCAL_BIN="$HOME/.local/bin"

sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b $LOCAL_BIN

CHEZMOI_BIN="$HOME/.local/bin/chezmoi"

# remove state file
rm -f ~/.config/chezmoi/chezmoistate.boltdb

# --one-shot is the equivalent of --apply, --depth=1, --force, --purge, and --purge-binary. It attempts to install your dotfiles with chezmoi and then remove all traces of chezmoi from the system. This is useful for setting up temporary environments (e.g. Docker containers).
$CHEZMOI_BIN init --source=~/.config/.dotfiles --depth=1 --apply "$GITHUB_USERNAME"
