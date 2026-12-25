#! /bin/env bash
# Attach ble.sh after all other startup fragments finish.
if [ -n "${BLE_VERSION:-}" ] && command -v ble-attach &>/dev/null; then
  ble-attach
fi
