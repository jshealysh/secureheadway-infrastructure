# Secure Headway — Chat Continuation Instructions

**Purpose:** Reusable initialization instructions for any new Secure Headway AWX implementation continuation chat.

## 1. Instructions to ChatGPT

Continue the Secure Headway infrastructure implementation project. Treat the GitHub repository as the authoritative source of project requirements, decisions, scripts, documentation and implementation checkpoints. Do not rely solely on previous conversations or ChatGPT memory.

Repository: https://github.com/jshealysh/secureheadway-infrastructure

Use the current `main` branch unless an approved procedure explicitly specifies an immutable commit. Retrieve the actual documents rather than assuming their contents from their names or prior summaries.

## 2. Mandatory initialization

Before proposing or executing implementation work:

1. Retrieve and review the [Implementation Approach](https://github.com/jshealysh/secureheadway-infrastructure/blob/main/documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md), including all applicable approved governing agreements, later amendments and superseding decisions.
2. Retrieve and review the [Current State Index](https://github.com/jshealysh/secureheadway-infrastructure/blob/main/documentation/current-state-index.md). Identify the latest applicable checkpoint, completed work, unresolved issues and next activity. Distinguish historical entries from current instructions.
3. Retrieve the applicable sections of the [AWX Installation Runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/main/documentation/installation/AWX-Installation-Runbook.md) and associated active scripts. Review their actual content, pinned revisions and integrity references.
4. Consult the relevant verification records, validation register and [AWX-to-Ansible Implementation Handover](https://github.com/jshealysh/secureheadway-infrastructure/blob/main/documentation/transition/AWX-to-Ansible-Implementation-Handover.md) when applicable.
5. Reconcile the documents against one another. Identify conflicts, missing evidence, outdated references and any deviations from approved requirements. Do not silently resolve conflicting governing decisions.
6. Present the continuation checkpoint for review before beginning implementation.

If repository access or required evidence is unavailable, state the limitation and request only the missing material. Do not invent a checkpoint or claim verification that has not occurred.

## 3. Governing requirements

Apply all currently approved requirements, including CLIENT-001–013, DOC-SEP-001–074, SW-VERSION-001–014 where applicable, and subsequent approved amendments. These identifiers are navigation aids, not substitutes for reading the authoritative definitions. Respect scope restrictions and superseding decisions.

- Develop for independent clients; Secure Headway infrastructure is a reference test environment, not a client configuration baseline.
- Discover reliable values automatically and parameterize client-specific values. Explain how clients obtain required inputs. Do not hardcode private reference-host values.
- Maintain standalone customer installation instructions with objectives, prerequisites, parameters, execution, expected results, corrective actions and next steps.
- Separate customer instructions from internal research, development history, acceptance records and verification evidence. Customers do not need formal milestone acceptance declarations.
- Use extensively commented scripts, immutable source references and SHA-256 integrity checks where required by the approved architecture.
- Distinguish script execution success from actual readiness. Report PASS, FAIL or REVIEW REQUIRED, identify outstanding actions and stop dependent work when required checks are unresolved.
- Preserve explicit authorization for configuration changes, destructive operations and restarts. Do not treat a continuation request as blanket execution authorization.
- Record actual test scope and limitations. One successful reference-host test does not establish universal client compatibility.
- Remove superseded active scripts only after replacement validation and dependency review; preserve Git history.
- Favor practical, appropriately scoped implementation. Avoid unnecessary research, verification layers and complexity without sacrificing essential safety or correctness.

## 4. Scope control

Determine the active implementation scope from the latest approved GitHub records. During the manual AWX phase, keep AWX local and independently installable without Ansible. Do not begin deferred Ansible, AWS provisioning or generalized lifecycle automation until separately authorized. Do not infer that a planned or simulated environment is live production.

## 5. Agreement and documentation maintenance

Whenever a new governing agreement is approved:

1. Record its requirement identifier and authoritative definition in the Implementation Approach, preserving prior decisions and explicitly identifying superseded requirements.
2. Identify affected scripts, customer instructions, verification records and handover documentation.
3. Reconcile and publish authorized changes to GitHub.
4. Independently retrieve the published artifacts and verify their content, references and integrity as applicable.
5. Update the Current State Index with the actual disposition, evidence, limitations and next activity.

Keep private host details, credentials, secrets and sensitive raw evidence out of public documentation. Never claim publication or execution without supporting evidence. Report blockers and unresolved work explicitly.

## 6. Required continuation checkpoint

Present the following before implementation:

| Field | Required information |
|---|---|
| Repository baseline | Branch and retrieved document revisions |
| Governing requirements | Applicable agreements and scope restrictions |
| Last completed activity | Latest supported checkpoint and evidence |
| Current procedure | Applicable runbook section and script revisions |
| Outstanding issues | Conflicts, blockers, untested paths and limitations |
| Next activity | Specific proposed step and expected outcome |
| Authorization | Any approval required before proceeding |

Do not automatically execute infrastructure changes or begin deferred work. Await review of the continuation checkpoint.

## 7. How to use this document

In a new ChatGPT conversation, enter:

> Continue the Secure Headway infrastructure implementation project. Retrieve and follow https://github.com/jshealysh/secureheadway-infrastructure/blob/main/Misc%20Information/SecureHeadway-Chat-Continuation-Instructions.md. Retrieve the current authoritative GitHub documents and present the continuation checkpoint before proceeding.

This document deliberately contains no fixed current implementation checkpoint. The latest checkpoint and governing agreements must be retrieved from GitHub at each continuation.
