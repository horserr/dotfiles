#! /bin/env bash
# Load ble.sh without attaching until the remaining startup fragments finish.
_blesh_path="$HOME/.local/share/blesh/ble.sh"
if [ -r "$_blesh_path" ]; then
  source -- "$_blesh_path" --attach=none
fi
unset _blesh_path
