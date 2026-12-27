# PKI requirements — PKI-001.1

Revision R01 | Approved direction and requirements, 2026-12-26; consolidated 2026-12-27. Implementation and runtime verification pending.

## Objective

An independent client selects an authorized environment, supplies or discovers configuration, deploys PKI, manages certificates, repeats configuration, recreates authorized targets or recovers persistent identities, and receives independently verified, automatically generated documentation. Secure Headway is the reference environment, not the client default. This extends [INFRA-001–015](../architecture/Client-Independent-Ansible-Implementation-Design.md) and applicable CLIENT-001–013. See [implementation approach](PKI-Implementation-Approach.md) and [scope and organization](PKI-Implementation-Scope.md).

## Governing requirements

| ID | Requirement |
|---|---|
| PKI-REQ-001 | Implement PKI independently of existing Secure Headway infrastructure. |
| PKI-REQ-002 | Separate client configuration from executable implementation code. |
| PKI-REQ-003 | Automatically discover and validate reliably obtainable environmental information. |
| PKI-REQ-004 | Independently verify the intended target and prerequisites before configuration. |
| PKI-REQ-005 | Support repeatable deployment and idempotent configuration. |
| PKI-REQ-006 | Establish a separate offline Root CA and online Issuing CA. |
| PKI-REQ-007 | Protect CA private keys, credentials and sensitive configuration. |
| PKI-REQ-008 | Provide configurable internal DNS and certificate trust distribution. |
| PKI-REQ-009 | Support authorized certificate issuance, renewal, revocation and expiry monitoring. |
| PKI-REQ-010 | Preserve certificate authority identity and required persistent state during configuration and recovery. |
| PKI-REQ-011 | Support independent backup, restoration and service recovery. |
| PKI-REQ-012 | Maintain certificate services independently of AWX availability. |
| PKI-REQ-013 | Independently verify actual PKI configuration and functionality. |
| PKI-REQ-014 | Automatically generate and validate client-specific implementation documentation. |
| PKI-REQ-015 | Support approved software version traceability and future infrastructure provider portability. |

## Client configuration

Distinguish explicitly configured inputs, safely discovered values, approved profile defaults and observed actual state. Discovery cannot authorize a target, override intended configuration or resolve uncertain values by guessing. Report REVIEW REQUIRED if required information is ambiguous or unavailable. Establish the minimal validated input contract in PKI-002; capture actual values privately when the relevant activity needs them, not all upfront.

| Input category | Required information and acquisition |
|---|---|
| Environment and target | Client/environment identity, provider selection, intended hostname and IPv4/subnet, explicit authorized target and execution mode |
| Networking | Intended gateway/resolvers (discover and confirm or configure), virtual switch, DNS zone, CA endpoint, permitted DNS/IP SANs; independently check conflicts and observed configuration |
| Resources | Client-approved vCPU, RAM, OS and persistent storage allocation/placement, approved Ubuntu release, host prerequisites |
| Access | Authorized management/service identities; protected credential references, never secret values in shared configuration |
| CA | Organization, root and issuer identity, creation or recovery intent, authorized certificate identities, cryptographic/profile selection |
| Lifecycle | Validity, renewal, expiry monitoring, revocation policy and client enforcement, trust distribution scope, protected backup/restore policy |
| Execution and output | Approved implementation/software revisions, private evidence and documentation destination, permitted operations and recovery prerequisites |

Automatically discover reliable host/guest OS details, processor/memory/disk availability, existing VM/adapter/disk identity, mounts, network configuration, installed versions, service state/listeners, time synchronization and public certificate metadata on authorized targets. Compare observations to approved intended state; do not copy expected values as actual results. No dependence on `ubuntu-pki-01` or its undocumented configuration.

## Execution modes and protected state

| Mode | Purpose |
|---|---|
| Deploy | Create an independent authorized environment; explicitly authorize new CA identity |
| Configure | Reconcile approved state, preserving identity, keys and data |
| Recreate | Rebuild an explicitly authorized target; preserve or restore persistent state |
| Recover | Restore existing identity, configuration and operational state from protected recovery material |
| Verify | Read-only inspection/verification and generation or regeneration of documentation; no service reconfiguration |

The VM, OS, approved software and DNS configuration are recreatable. The root signing key, intermediate signing key/certificates, CA identity and application-required issuance/revocation state, protected configuration and recovery material must be preserved. Do not silently initialize a new CA during reconfiguration or recovery. Root key operations remain manual and offline; protect issuer access. Retain historically verified evidence, not just regenerated current reports. Demonstrate restoration in an explicitly authorized isolated scope that cannot serve as a competing live issuer; verify preserved identity and state. Recovery must remain independently executable when AWX is unavailable. Compromise requires a separately approved replacement/revocation plan, not routine restore.

Reference guidance for detailed design: [NIST SP 800-57 Part 1](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final), [RFC 5280](https://www.rfc-editor.org/info/rfc5280/) and [Smallstep step-ca overview](https://smallstep.com/docs/step-ca/). These are research inputs, not claims of conformance or finalized software selection. Validate actual revocation and client enforcement behavior; do not claim immediate rejection where only renewal denial or expiry is supported.

## Verification requirements

Define independent checks for every milestone, including positive and negative cases where applicable. Collect actual results, not just task completion. No PASS without observed evidence. Tests below remain pending.

| ID | Activity | Required result |
|---|---|---|
| PKI-V01 | Target identity | Authorized client, environment and target independently verified |
| PKI-V02 | Operating system | Approved Ubuntu release and prerequisites verified |
| PKI-V03 | Network | Intended addressing, connectivity, DNS and time synchronization verified |
| PKI-V04 | Software | Approved exact component versions verified |
| PKI-V05 | DNS | Intended internal records resolve correctly |
| PKI-V06 | CA hierarchy | Approved root and intermediate certificate chain verified |
| PKI-V07 | Key protection | Key/credential protection verified without disclosure |
| PKI-V08 | Certificate issuance | Authorized request succeeds; unauthorized request rejected |
| PKI-V09 | Certificate validation | Trusted identity succeeds; incorrect identity, expired or untrusted certificate rejected |
| PKI-V10 | Certificate renewal | Renewal and application of replacement certificate verified |
| PKI-V11 | Certificate revocation | Actual revocation and client enforcement behavior matches approved policy |
| PKI-V12 | Service recovery | Automatic recovery following an approved restart |
| PKI-V13 | Idempotence | Repeat execution preserves intended state without unintended actions |
| PKI-V14 | Backup and restoration | Required CA identity and state recover correctly |
| PKI-V15 | Documentation | Generated documentation accurately matches observed state and results |
| PKI-V16 | Client independence | Alternate configuration uses same implementation without source changes |

An alternate configuration fixture is a useful first test, not proof of deployment portability. Actual independent client-like installation using a packaged release, distinct hostnames/network/trust and approved external dependencies is the later client-test objective. Do not silently substitute a test fixture or skip failed checks.

## Generated documentation

Produce client-specific configuration baseline, infrastructure/CA diagrams, DNS/network information, software versions, lifecycle/operations and recovery guidance, verification results and implementation summary as applicable. Generate observed details from allowlisted structured evidence; distinguish authored design and procedures from expected configuration and observed state. Retain history, provenance and status; validate accuracy and completeness, screen secrets and keep the client's artifacts private. A documentation failure blocks completion. See PKI-DOC-001–014 in the [scope and organization](PKI-Implementation-Scope.md).
