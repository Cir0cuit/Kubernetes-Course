#!/bin/bash
# heartbeat.sh - prints a line every 5 seconds; exits cleanly on SIGTERM
trap 'echo "received SIGTERM, shutting down cleanly"; exit 0' TERM
i=0
while true; do
  i=$((i + 1))
  echo "heartbeat count=$i node=$(hostname)"
  sleep 5 & wait $!
done
