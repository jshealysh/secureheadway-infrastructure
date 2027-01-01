# Secure Headway Infrastructure — AWX-CD-001A.6
## Independent Recovery Remediation — Approval and Implementation Gate Record

Revision R01 | 2026-12-28 | APPROVED AND PUBLISHED — development design/contract only; implementation and qualification pending.

### 1. Approval

On 2026-12-28 the administrator explicitly approved CD-F07.1 through CD-F07.5, the existing native AWX Operator 2.19.1 backup/restore approach and the recommended default recovery objectives. Reviewed repository baseline [203744d8bb25c48ebe0e8ce2a17db3de133d7cc5](https://github.com/jshealysh/secureheadway-infrastructure/commit/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5). CLIENT-014 and REL-009 remain governing requirements; no alternate client installer, no unapproved dependency upgrade, no additional mandatory VM disk, no new backup server, and no change to prior rejected A.2 scope, historical evidence, SW-VERSION-001–014 / SV-D02–14 deferral or separately approved PKI sequencing.

Approved defaults: backup after initial successful AWX-010, after meaningful changes, before upgrades/maintenance, at least daily on active-use days; manual operation in this phase. Recovery point objective 24 hours, recovery time objective 8 working hours, at least two independently protected recovery points. These targets are customer-changeable planning defaults, not guaranteed or demonstrated results. Actual target-specific storage, encryption/key custody and recovery windows must be selected and verified without disclosing secrets.

### 2. Publication and implementation dispositions

| ID | Approved and published | Outstanding implementation and qualification |
|---|---|---|
| CD-F07.1 | Operational recovery scope, default objectives, independent copy and retention documented in the recovery runbook R01. | Native procedure release after all other gates. |
| CD-F07.2 | Pinned native AWXBackup resource contract, staging and capacity controls, exact three-file payload and status evidence. | Actual staging/backup implementation and tested management image identity, capacity, complete backup verification. |
| CD-F07.3 | Protected off-VM backup and independent key/access/provenance requirements and transfer approach. | Actual encrypted export/import method and verified recoverable artifact; test retrieval/decryption/corrupt archive rejection. |
| CD-F07.4 | Native AWXRestore from PVC/backup_dir on new isolated target; shared installation branch and consumer contract, no normal fresh app deployment before restore. | Precise code-level design and coherent script revisions for AWX-008, AWX-009 and affected guards/evidence. No executable recovery branch published in this documentation checkpoint. |
| CD-F07.5 | V01–V08 native verification and separate V09 release-only qualification, no fabricated PASS, protected reference environment. | Actual restore, credential decryptability, expected restored data, AWX-010 smoke, restart persistence and RPO/RTO measurement. |

[AWX Recovery Runbook R01](../../../operations/AWX-Recovery-Runbook.md) is the single approved recovery design; explicitly not yet an independently executable recovery guide. [AWX Installation Runbook](../../../installation/AWX-Installation-Runbook.md) links the recovery gate without altering normal installation sequence.

### 3. Source-level implementation blocker

The pinned Operator already includes AWXBackup/AWXRestore support and accepts explicit PostgreSQL image pins; native source tasks produce backupClaim and backupDirectory and restoreComplete. Use the same approved PostgreSQL digest sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4. No new image or version. Current AWX-008 R06 guest R04 only accepts normal recovery=="no", creates the application CR in a strictly staged fresh deployment, verifies live manifest and records its own new AWX and PVC identities. AWX-009's guest checks an AWX-008 matching PASS chain. Restore creates the AWX CR itself and restores secrets/data; do not create a conflicting empty AWX CR or hand-write prior evidence. Determine exact integration revisions, preserve normal installation and security gates, and implement verified recovery evidence plus export/import before treating CD-F07 as implemented. Source analysis is not execution.

### 4. Continuation

Publication records approved scope and supported native resource contracts. No executable script, playbook, dependency pin, controller, backup, credential, guest VM, PKI or reference infrastructure changed. Actual backup or recovery test requires independent authorization for an isolated target. Complete the precise recovery-mode implementation and readback before closing A.6 or claiming A.7 final verification readiness. After implementation, proceed to A.7 and A.8, AWX-CD-001B corrected clean qualification including protected recovery, and AWX-CD-002 independent packaging and release qualification. No client bundle or operational recovery capability is claimed.
