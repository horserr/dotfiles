To start it once:

systemctl --user daemon-reload
systemctl --user enable --now mihomo.service
systemctl --user status mihomo.service

Notes:

- LimitNOFILE=1048576 matches your hard limit here, so no startup failure.
- If you want it running at boot without logging in, also run loginctl enable-linger "$USER".
- TUN stays off (tun.enable: false). If you later turn it on, this user unit can't create /dev/net/tun; you'd need sudo setcap cap_net_admin,cap_net_raw+ep ~/.local/bin/mihomo (redone after each chezmoi external refresh) or a system-level unit.

What can systemd --user do?
| Capability            | What it does                                   |
| :-------------------- | :--------------------------------------------- |
| Background services   | Run applications and daemons in the background |
| Automatic startup     | Start services when you log in                 |
| Auto-restart          | Restart crashed applications automatically     |
| Scheduled tasks       | Run jobs periodically using timers             |
| Socket activation     | Start applications when a connection arrives   |
| Path monitoring       | Trigger jobs when files or directories change  |
| Dependency management | Start services in a particular order           |
| Logging               | Collect service logs through journald          |
| Resource management   | Apply CPU and memory limits where supported    |
| Process isolation     | Apply security restrictions to services        |
| Service supervision   | Track, stop, start, and monitor processes      |

How I recommend configuring your remote machine
First, enable lingering:
sudo loginctl enable-linger "$USER"


Check whether it is enabled:
loginctl show-user "$USER" -p Linger


Expected:
Linger=yes


Now you can use tmux normally:
tmux new -s development


Detach using:
Ctrl+B, then D


Reconnect later:
tmux attach -t development


Meanwhile, your systemd user services can continue running independently of SSH and tmux.

For example:
systemctl --user enable --now myapp.service


4. How to verify lingering actually works
Try this experiment:
1. Enable lingering.
2. Log out of SSH completely.
3. Wait a minute.
4. SSH back into the machine.
5. Run:
loginctl show-user "$USER" -p Linger -p State


And:
systemctl --user is-active


You can also inspect your user manager:
systemctl status "user@$(id -u).service"


With lingering enabled, your user manager should remain active even when you have no SSH sessions.
