#! /bin/env bash
if command -v "uv" &>/dev/null; then
	alias uvr='uv run'
	alias uvt='uv tool'
fi
