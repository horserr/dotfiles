#!/bin/bash
set -euo pipefail

# sudo apt update && sudo apt upgrade -y

sudo chown -R "$(id -u):$(id -g)" "$HOME"
