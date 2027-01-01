#!/command/with-contenv bash
set -euo pipefail

export HOME="/home/$DESKTOP_USER"
cd "$HOME"

exec /usr/local/bin/vnc-init.sh
