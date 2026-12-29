# CityCare Task 11: fault tracing and fixes

- [troubleshooting.md](troubleshooting.md): five tickets with checks by layer, one fix and prevention
- [outputs/final-test-table.md](outputs/final-test-table.md): reachability results
- outputs/fault1.txt to fault5.txt: captured while each fault was active
- outputs/after-fault1.txt to after-fault5.txt: show output after all fixes

```mermaid
flowchart LR
  A[Symptom] --> B[Layer 1] --> C[Layer 2] --> D[Layer 3] --> E[Layer 4] --> F[One fix] --> G[Test again]
```

- [faults.md](faults.md): fault changes and fixes
- [configs/](configs/): working device configs
- `baseline.pkt`: working network (never save it with a fault active)

![Topology](citycare-topology.png)

- [outputs/after-fault5-browser.png](outputs/after-fault5-browser.png): records page loading after the fix
