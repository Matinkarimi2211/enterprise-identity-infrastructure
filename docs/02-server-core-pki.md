# 02 | Enterprise PKI on Windows Server 2025 Core

**Host:** dedicated new domain-joined CA VM. **Change scope:** CA installation and enterprise directory objects. Never run on an existing CA. The original implementation uses remote MMC/RSAT and PowerShell, not a GUI installation on the CA.

## Prepare

Install Server Core, set a stable address, internal DNS, approved time source and the permanent server name before domain join. Verify updates and the secure channel. The following commands illustrate the workflow; only execute changes on a designated new VM with console access.

```powershell
Get-NetIPConfiguration
Resolve-DnsName dc01.corp.example
w32tm /query /source
# After approved naming and DNS configuration:
Add-Computer -DomainName corp.example -Credential (Get-Credential) -Restart
# After reboot:
nltest /sc_verify:corp.example
Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain
```

Decide the hierarchy, CA common name, validity, key provider/size, CRL intervals, publication locations, enrollment permissions and recovery strategy before issuing certificates. The case study used a single-tier enterprise root. A higher-assurance environment may require an offline root and a separate issuing CA. For mixed endpoints, design a reachable HTTP CDP/AIA where needed **before issuance**; changing publication later does not rewrite existing certificates. Do not distribute private keys or disable revocation validation.

## Install

Review [03-Install-LabCA.ps1](../powershell/03-Install-LabCA.ps1). It writes a minimal CAPolicy.inf with default templates disabled, installs the CA role and creates an example enterprise root. It does not configure final publication URLs or production templates. This is a lab starting point, not a complete PKI build. Complete and validate publication configuration before issuing any service certificates.

## Remote administration

On the authorized management host (Desktop Experience or workstation with suitable RSAT), install AD CS administration tools using the OS-appropriate package. For example, on a Windows Server management host:

```powershell
Install-WindowsFeature RSAT-ADCS-Mgmt, RSAT-AD-PowerShell
Enter-PSSession -ComputerName ca01.corp.example
Get-Service CertSvc
Exit-PSSession
```

Use `certsrv.msc`, `certtmpl.msc` and `pkiview.msc` remotely; restrict who can manage/issue certificates. Use [04-Inspect-PKI.ps1](../powershell/04-Inspect-PKI.ps1) locally on the CA. Some certificate template publishing commands require execution directly on the CA or an appropriately delegated session (avoid unsafe credential delegation just to solve a double hop).

## Template and lifecycle policy

Publish only reviewed templates required by the service: DC authentication, NPS server authentication and a restricted web-server template for the portal. Avoid broad enrollment rights and any dangerous combination of requester-controlled subjects with authentication EKUs. Enable CA auditing, monitor expiration and CRL freshness, verify the CA trust chain, and keep encrypted off-host backups of the CA key, database and configuration. Use supported AD CS backup/restore procedures; never roll an active issuing CA back to a VM snapshot. Validate recovery in isolation.

**Gate:** CA service healthy, trust and publication verified, template ACLs reviewed, backups protected, no issuance until CDP/AIA is approved. See [certificate issuance](03-ldaps-and-certificates.md).
