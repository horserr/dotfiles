# Attach ble.sh after completion and prompt initialization.
if [ -n "${BLE_VERSION:-}" ]; then
  ble-attach
fi
