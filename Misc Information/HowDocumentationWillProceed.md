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

## Proposed partitioning afety gates

| Gate | Verification requirement                                                   |
| ---- | -------------------------------------------------------------------------- |
| G01  | Correct Ubuntu hostname                                                    |
| G02  | Independently verified Hyper-V attachment                                  |
| G03  | Approved persistent device path exists                                     |
| G04  | Device path resolves to a valid block device                               |
| G05  | Device is a whole disk                                                     |
| G06  | SCSI topology matches approved attachment                                  |
| G07  | Capacity is exactly 42949672960 bytes                                      |
| G08  | Device is not an ancestor of the root filesystem                           |
| G09  | No existing partitions                                                     |
| G10  | No existing filesystem or partition signatures                             |
| G11  | No active mounts                                                           |
| G12  | No device holders                                                          |
| G13  | No active swap usage                                                       |
| G14  | Device is writable                                                         |
| G15  | Explicit partitioning authorization                                        |
| G16  | Device identity and safety checks repeated immediately before partitioning |

## Future partitioning workflow

```mermaid
flowchart TD
A["Verified Hyper-V disk attachment"] --> B["Discover Linux device topology"]
B --> C["Resolve approved persistent device path"]
C --> D{"Verify disk identity and capacity"}
D -->|PASS| E{"Verify root disk exclusion"}
E -->|PASS| F{"Verify disk is empty and unused"}
F -->|PASS| G{"Explicit partitioning authorization"}
G -->|PASS| H{"Repeat safety checks"}
H -->|PASS| I["Create GPT partition"]
I --> J["Wait for device discovery"]
J --> K{"Independent partition verification"}
K -->|PASS| L["Partitioning milestone PASS"]
L --> M["Await separate formatting authorization"]
D -->|FAIL| X["STOP — Investigate"]
E -->|FAIL| X
F -->|FAIL| X
G -->|FAIL| X
H -->|FAIL| X
K -->|FAIL| X
```
