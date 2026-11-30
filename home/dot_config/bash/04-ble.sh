# Load ble.sh without attaching until the remaining startup fragments finish.
path="$HOME/.local/share/blesh/ble.sh"
if [ -r "$path" ]; then
  source -- "$path" --attach=none
fi
unset path
