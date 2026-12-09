# PowerShell workflow

These are newly authored, sanitized examples of the command-driven implementation, not a byte-for-byte export of the original scripts. Use Windows PowerShell 5.1 on the intended administrative host with required modules/permissions. No script is a one-click production installer.

| Script | Type | Host |
|---|---|---|
| 01-Inspect-Directory.ps1 | Read-only | AD administration host |
| 02-New-LabGroups.ps1 | Change | AD administration host, approved lab OU |
| 03-Install-LabCA.ps1 | Change | New domain-joined Server Core lab VM only |
| 04-Inspect-PKI.ps1 | Read-only | CA |
| 05-Export-PublicRoot.ps1 | Export public certificate | Trusted Windows administration host |
| 06-Test-Ldaps.ps1 | Read-only | Trusted Windows test client |
| 07-Install-NPS.ps1 | Change | Domain-joined Desktop Experience lab VM |
| 08-New-RadiusClient.ps1 | Change | NPS |
| 09-Get-NpsEvents.ps1 | Read-only | NPS |

Use `-WhatIf` for a dry run of scripts marked Change where supported by their wrapper; it does not simulate the resulting deployment. Run a read-only preflight, then make one approved change at a time. Review all prerequisites and manual gates. Certificate templates and NPS network policies require supported tools and careful manual selection; they are not automated here. Avoid logging secret-bearing command arguments; the NPS API requires a string, so the script reduces but cannot eliminate plaintext exposure in process memory. Rotate secrets if exposure is suspected.

See the [ordered implementation guides](../README.md#implementation-path).

## Static tests

From the repository root, run `Invoke-Pester -Script ./tests/Portfolio.Tests.ps1` with Pester 3.4 on an authorized test workstation. These tests inspect source and do not execute deployment scripts. Do not weaken script execution policy to run them. See [review limitations](../validation/review.md).
