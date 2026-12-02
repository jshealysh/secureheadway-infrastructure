## How I recommend proceeding

### Rather than attempting to generate the entire installation runbook in one operation, I recommend developing it incrementally, with individual review and acceptance gates.

| Proposed substep | Deliverable                                   |
| ---------------- | --------------------------------------------- |
| AWX-012C.3.1     | Infrastructure planning and preflight         |
| AWX-012C.3.2     | Ubuntu autoinstall and NoCloud configuration  |
| AWX-012C.3.3     | Hyper-V provisioning and Ubuntu installation  |
| AWX-012C.3.4     | PostgreSQL disk configuration                 |
| AWX-012C.3.5     | Ubuntu and K3s prerequisites                  |
| AWX-012C.3.6     | K3s installation and persistent storage       |
| AWX-012C.3.7     | AWX Operator installation                     |
| AWX-012C.3.8     | AWX application installation and connectivity |
| AWX-012C.3.9     | Persistence and restart verification          |
| AWX-012C.3.10    | AWX controller configuration and smoke test   |
| AWX-012C.3.11    | Consolidation and documentation validation    |

Each section should independently satisfy our documentation requirements, including complete commented scripts where available, actual historical evidence, verification criteria and clearly identified gaps. Any reconstructed scripts must be labeled as such.

This incremental approach is for documentation quality and source verification, not to circumvent the tool restriction.
