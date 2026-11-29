#!/usr/bin/env bash
# First-line health snapshot for the Ubuntu lab PC.
set -u
echo "===== hostname ====="
hostname
echo
echo "===== uptime ====="
uptime
echo
echo "===== memory ====="
free -h
echo
echo "===== disk ====="
df -hT
echo
echo "===== addresses ====="
ip -br addr
echo
echo "===== listening SSH (if present) ====="
if command -v ss >/dev/null 2>&1; then
  ss -lnt | awk 'NR==1 || /:22$/'
fi
