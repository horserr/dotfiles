[dialer proxy](https://wiki.metacubex.one/en/config/proxies/dialer-proxy/)

[configuration tutorial](https://github.com/HenryChiao/MIHOMO_YAMLS/wiki)

[configuration official wiki](https://wiki.metacubex.one/config/)

[mihomo alpha](https://github.com/MetaCubeX/mihomo/tree/Alpha)

[rule sets](https://github.com/Sukkaw/Surge)

[configuration example](https://github.com/yyhhyyyyyy/selfproxy/tree/main/Mihomo)

[free servers](https://github.com/Pawdroid/Free-servers)

# fix

mihomo, error: Start Mixed(http+socks) server error: listen tcp 127.0.0.1:7890: bind: An attempt was made to access a socket in a way forbidden by its access permissions. how to fix

<details>
  <summary>diagnosis: likely due to `winnat` (for wsl, wslc, docker) port occupation</summary>
  This error (Windows `WSAEACCES` / 10013) means **mihomo** cannot bind to `127.0.0.1:7890`. Even though it reads like a "permissions" issue, the most common culprits are a **stuck/conflicting process** already holding the port, a **Windows excluded/reserved port range** (Hyper-V / WSL2 / Docker / `winnat`), or **security/firewall software** blocking local socket binds.

---

### 1. Check if Another Process Is Already Using `7890`

Leftover mihomo/Clash cores, GUI clients, or dev servers often keep the port open.

- **Windows (PowerShell as Admin):**

```powershell
Get-NetTCPConnection -LocalPort 7890 -ErrorAction SilentlyContinue | Select-Object LocalAddress,LocalPort,State,OwningProcess

```

If you get a PID, inspect and stop it (if it’s a stray proxy core):

```powershell
Get-Process -Id <PID>
Stop-Process -Id <PID> -Force

```

- **Linux / macOS:**

```bash
ss -tulpn | grep 7890        # or: lsof -i :7890

```

### 2. Change the Mixed Port (Fastest Fix)

If you don't specifically need `7890`, switch to an unused high port (e.g., `7891`, `17890`, `27890`) in your GUI settings or `config.yaml`:

```yaml
mixed-port: 7891
```

_(Remember to update your system proxy / browser / CLI `HTTP_PROXY` / `ALL_PROXY` settings to match.)_

### 3. Check Windows Excluded Port Ranges (Hyper-V / WSL2 / Docker)

On Windows, Hyper-V/WSL2/containers can reserve port ranges that don't show up in normal active connections, causing `bind` permission errors.

```cmd
netsh interface ipv4 show excludedportrange protocol=tcp
netsh interface ipv6 show excludedportrange protocol=tcp

```

If `7890` falls inside one of those ranges:

- **Preferred:** Use a different port outside the excluded range (Step 2).
- **If you must restart `winnat` (Admin Command Prompt):** Note that restarting `winnat` can briefly disrupt virtual networking/Docker/WSL:

```cmd
net stop winnat
net start winnat

```

_(A full reboot sometimes clears stale reservations after Windows updates.)_

### 4. Check Antivirus, Firewall, or Conflicting Network Hooks

- Temporarily pause third-party antivirus/EDR/VPN/proxy apps (or add an exclusion for the mihomo binary and GUI client), then retry.
- Make sure you don't have **two** Clash/mihomo clients (or a service core + desktop app) both configured to auto-start on `7890`.

### 5. Check Config Conflicts (`bind-address` / Duplicate Listeners)

- In `config.yaml`, verify you don't have both `mixed-port: 7890` **and** a conflicting `listeners:` entry binding the same address/port.
- If `bind-address` or `listen` is set, confirm the IP actually belongs to a local interface (loopback `127.0.0.1` is normally fine, unless IPv6/firewall rules are interfering).

---

If none of those clear it, share your **OS**, **client/GUI** (e.g., Clash Verge Rev, Mihomo Party, CLI), and the output of `Get-NetTCPConnection -LocalPort 7890` / `excludedportrange`.

</details>
