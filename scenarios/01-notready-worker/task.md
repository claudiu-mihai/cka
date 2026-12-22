# Fix a NotReady worker node
> Domain: Troubleshooting · Weight: 7% · ~8 min

Node `cka-worker2` is reporting `NotReady`.

1. Find out why and fix it so that `cka-worker2` becomes `Ready`.
2. The fix must be **persistent**: the node must still come back `Ready` after a reboot.

Access the node with: `cka ssh cka-worker2`  (on the exam: `ssh cka-worker2` then `sudo -i`)
