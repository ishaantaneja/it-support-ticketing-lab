#!/usr/bin/env bash
# First-line network capture for the Ubuntu lab PC.
# Usage: collect-linux-network.sh [target]
set -u
TARGET="${1:-1.1.1.1}"

echo "===== ip addr ====="
ip addr
echo
echo "===== ip route ====="
ip route
echo
echo "===== ping ${TARGET} ====="
ping -c 4 -- "${TARGET}"
echo
echo "===== DNS ====="
if command -v nslookup >/dev/null 2>&1; then
  nslookup "${TARGET}"
elif command -v getent >/dev/null 2>&1; then
  getent hosts "${TARGET}" || getent ahosts "${TARGET}"
else
  echo "nslookup and getent are not available."
fi
