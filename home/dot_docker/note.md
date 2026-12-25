# Key Caveats When Using docker compose Remotely

Because docker compose executes on your Windows machine while sending API instructions to the remote Docker daemon, keep three path and file behaviors in mind:

- Compose files live locally. Your docker-compose.yml and .env files are read from your local Windows directory.
- Build contexts transfer over the network. If your Compose file has a build: section, your local CLI zips and sends the build context directory over your SSH or TCP connection to the remote daemon.
- Bind mounts use remote host paths. Any host paths in volumes: (for example, ./data:/app/data or /var/data:/data) are evaluated on the remote server, not your Windows machine. Using named volumes (volumes: mydata:) or explicit remote Linux paths avoids Windows path errors on the remote host.
