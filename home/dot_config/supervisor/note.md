[document](https://supervisord.org/)

Other services worth managing with Supervisor

Service	Suitable?
rclone mount	Yes
autossh	Yes
syncthing	Yes
Jupyter server	Yes
Local LLM inference server	Yes
Custom Python or Node.js API	Yes
Docker daemon	Prefer system service
System firewall	Prefer system service
Periodic backup scripts	Prefer cron or systemd timers
ML training jobs	Prefer Pueue
