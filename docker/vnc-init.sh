#!/bin/bash
set -euo pipefail

umask 077

VNC_DIR="$HOME/.config/tigervnc"
mkdir -p "$VNC_DIR"

# Configure optional VNC authentication.
if [[ -n "${VNC_PASSWORD:-}" ]]; then
	if [[ ${#VNC_PASSWORD} -lt 6 ]]; then
		echo "VNC password must be at least 6 characters."
		exit 1
	fi

	printf '%s\n' "$VNC_PASSWORD" |
		tigervncpasswd -f >"$VNC_DIR/passwd"

	unset VNC_PASSWORD
else
	rm -f "$VNC_DIR/passwd"
fi

if [[ -s "$VNC_DIR/passwd" ]]; then
	chmod 600 "$VNC_DIR/passwd"
fi

# Configure Openbox.
cat >"$VNC_DIR/xstartup" <<'EOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec openbox-session
EOF

chmod +x "$VNC_DIR/xstartup"
