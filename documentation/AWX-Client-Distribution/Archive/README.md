# AWX distribution — historical engineering archive

These records preserve approved decisions, superseded implementation details, previous qualification results, historical inventories and engineering fixtures. They are not an installation or client package creation runbook.

- [Implementation-Assessment](Implementation-Assessment): original inventory, findings and remediation plan.
- [Remediation](Remediation): approved remediation, documentation and implementation history.
- [Previous-Qualification-Revisions](Previous-Qualification-Revisions): previous local qualification records and original R01 staging utility with its matching manifest.
- [Component-Inventories](Component-Inventories): earlier component identity inventories.
- [Engineering-Verification](Engineering-Verification): historical verification reports and revision-specific tests.
- [Relocation register](CLIENT-021-Relocation-Register.json): original and relocated paths, original blob identities and disposition.

The complete original tree is preserved at [pre-reorganization commit cb6d5d759fbf](https://github.com/jshealysh/secureheadway-infrastructure/tree/cb6d5d759fbf00bd44378cd7cdb093ad761fd18e/documentation/AWX-Client-Distribution). Relative Markdown links have been reconciled, including superseded guide headings redirected to their current corresponding headings for reference only; original historical command examples, commit-specific URLs, hashes, evidence values and code remain provenance. Refer to the original matching revision (not the current working tree) to reproduce older tests; they may require multiple historical source roots and their original layout. The R01 staging utility is superseded for client packaging; its matching manifest is preserved beside it. No old tests or staging utility should be executed as routine installation or packaging.

Use [Requirements and Design](../Requirements-and-Design/README.md), [Qualification](../Qualification/README.md), and the [Client Package Creation Runbook](../Client-Package-Creation/AWX-Client-Package-Creation-Runbook.md) for current work.

## CLIENT-021 source verification

90 records relocated (79 archived, six design/requirements, five current qualification records/fixtures). All original Git blob identities are retained in the register; only relative Markdown navigation and two current fixture path lookups were adjusted. All 57 R20 manifest components and ReleaseManifest.json, including all installation/security-control code and the smoke playbook, remain byte-identical. Package creation scripts/profile and their tests are unchanged. Offline deterministic 58-entry builder and 15 rejection cases, CMS positive/ten negative cases, and relocated runtime/image fixture eight positive/31 negative cases passed. No native Windows test, key generation, trust enrollment, package signing, actual installation or recovery was performed for this reorganization. Remaining qualification gates are unchanged.
