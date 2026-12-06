#!/usr/bin/env bash
set -e
source "$LAB_DIR/vm/lib.sh"
# pornește întotdeauna de la un cluster curat v1.34 (init + Calico + join)
vm_wipe
vm_bootstrap
