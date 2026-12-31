# AWX-CD-001B — Native installation qualification results R01

## Scope and disposition

**PASS — fresh authoritative installation, including AWX-010 functional verification, AWX-011 final verification and AWX-012 installation closure.** Operator executed the installation on the physical Windows 11 Hyper-V host and supplied native PowerShell and AWX UI output through the qualification conversation. This is review of operator-supplied evidence; no independent remote access to the VM or its private evidence files was performed.

Qualified source: R20, commit `735d1710bc6ac2077b05cba681fedd381776aa4b`; launcher R13; AWX-010 functional R06 / consolidated controller AWX-011/012 R07. R20 was a documentation-only update from R19; native smoke PASS at R19 commit `90a457480bf79bf504b484a0e00e6f529e332e8c` was consumed by R20 AWX-011/012. Earlier steps used their respective authenticated revisions during remediation; AWX-011/012 verified the matching current evidence lineage and no pending markers. No earlier evidence is rewritten or represented as having run at R20.

| Activity | Operator evidence / outcome |
|---|---|
| AWX-001 | Applicable host prerequisites confirmed; hardware and Hyper-V checks passed; operator confirmed blocking findings resolved. |
| AWX-002 | Explicit new installation identity, authenticated Ubuntu trust artifacts, downloaded ISO expected and actual hashes equal, configuration/NoCloud seed readiness passed. |
| AWX-003 and AWX-003V | Fresh VM created, installation media detached, 32 unique VM/OS checks passed, zero failures/unresolved results. |
| AWX-004 | Dedicated database disk and automatic mount after restart verified. |
| AWX-005 | Persistent Ubuntu Kubernetes prerequisites and swap handling verified after restart. |
| AWX-006 | K3s and dedicated PostgreSQL PV verified after restart. |
| AWX-007 | Operator resources/workload/readiness verified after restart. |
| AWX-008 | AWX deployment, verified HTTPS, administrator access and password change completed; final prerequisite evidence accepted by later controller. |
| AWX-009 | Restart, stable database identity, selected existing data and HTTPS/API verified. |
| AWX-010 | Existing manual job 3 successful, five expected tasks, clean localhost recap; native R19 functional observation PASS without new job or live observer. |
| AWX-011 | R20 native Verify PASS: CD-A7-V01/V02, V03, V04, V05; current host, storage, K3s, Operator, AWX, database and TLS verified. |
| AWX-012 | R20 native Close PASS: current evidence/health rechecked; CD-A7-V06/V07 PASS, authorized Process/User pointers removed only; installation artifacts retained. |

Observed qualification configuration: Ubuntu 24.04.5 LTS, four vCPU, 12 GiB startup RAM, 80 GiB OS disk, 100 GiB dynamic database disk and 80 GiB PostgreSQL PV; K3s v1.37.4+k3s1, AWX Operator 2.19.1, AWX 24.6.1. These are observed qualification settings, not new mandatory minimums. Smoke playbook remains exact 720 bytes, SHA-256 `16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5`.

## Evidence custody and limitations

Private original records remain in the operator's selected installation Verification directory, including the R19 AWX-010-Observed record, R20 AWX-011-Verification record and R20 AWX-012-Closure record. Only sanitized outcomes are published; no private addresses, paths, credentials, certificates, tokens, host identity or raw customer evidence. Initial independent backup disposition: **DEFERRED**, native restore: **NOT APPLICABLE** for the fresh installation. No RPO/RTO established. Earlier native runtime observation of job 3 captured correct CRI identity, but full separate engineering observation is not certified because the earlier collection failed afterward. The functional smoke objective is complete under CLIENT-019; separate engineering release qualification remains pending.

**AWX-CD-001B is complete for native fresh installation and closure.** This is not commercial release approval. Proceed to [AWX-CD-002](AWX-CD-002-Client-Qualification-Bundle-R01.md) for package construction, independent release authentication, clean package-only installation, separate engineering qualification, backup/restore and release readiness.
