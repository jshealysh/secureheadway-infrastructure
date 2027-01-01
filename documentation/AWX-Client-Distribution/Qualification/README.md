# AWX distribution — current qualification

| Record | Status / purpose |
|---|---|
| [AWX-CD-001B native installation qualification](AWX-CD-001B-Native-Installation-Qualification-Results-R01.md) | Operator-supplied R20 fresh installation and closure PASS; backup deferred |
| [AWX-CD-002 package construction](AWX-CD-002-Client-Qualification-Bundle-R01.md) | Unsigned exact 58-entry payload verified; signed package not yet created |
| [Signing and authentication design and offline results](../Requirements-and-Design/AWX-CD-002.1-Client-Package-Signing-and-Authentication-R01.md) | Offline checks passed; actual Windows qualification pending |
| [Separate AWX-010 engineering procedure](../Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R19.md#separate-engineering-verification-not-a-customer-installation-step) | Existing approved R19 procedure also applies to unchanged R20 controller; pending separate authorized execution |

The [package creation runbook](../Client-Package-Creation/AWX-Client-Package-Creation-Runbook.md) remains the developer's next activity. Retain private native evidence on the operator's host; publish only sanitized results.

Engineering fixtures applicable to the unchanged R20 controller, guest probe and hardware script are in [Engineering-Verification](Engineering-Verification). They are not customer installation steps. Their actual Windows/native coverage is not asserted by this reorganization. Earlier revision-specific fixtures are archived.

Outstanding: real signer creation, independent trust enrollment, signed package authentication, clean package-only installation, separate engineering observation and independent backup/restore evidence, commercial release approval.
