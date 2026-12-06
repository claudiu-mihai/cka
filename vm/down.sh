#!/usr/bin/env bash
# Oprește VM-urile (implicit) sau le șterge (--delete).
for vm in cka-cp cka-w1; do
  if [ "${1:-}" = "--delete" ]; then limactl delete -f "$vm"; else limactl stop "$vm"; fi
done
