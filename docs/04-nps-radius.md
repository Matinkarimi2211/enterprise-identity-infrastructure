# 04 | Windows NPS / RADIUS

**Host:** Windows Server 2025 Desktop Experience, domain joined, fixed IP. NPAS/NPS is not available on Server Core. The CA is a separate service.

1. Verify domain membership and network identity. Run [07-Install-NPS.ps1](../powershell/07-Install-NPS.ps1) on an approved new host. In `nps.msc`, register NPS in Active Directory using the authorized account (adds it to RAS and IAS Servers). Verify that registration and local processing of requests are correct.
2. Enroll and verify the [CA-issued NPS certificate](03-ldaps-and-certificates.md). Use the server DNS name in client profiles; avoid a self-signed exception.
3. Reserve the management addresses of the APs before enrollment. Use [08-New-RadiusClient.ps1](../powershell/08-New-RadiusClient.ps1), once per verified AP, with the secret configured securely on the AP/profile. Do not use wildcard client ranges. Require Message-Authenticator where supported and validate compatibility; patch NPS and APs. Microsoft documents an IAS restart after adding clients; schedule it, then check service status. Do not assume a configuration change has loaded.
4. Permit AP-to-NPS UDP 1812 (authentication) and 1813 (accounting). RADIUS in this deployment is conventional UDP, not RadSec; restrict the management path accordingly. Do not describe the entire RADIUS transport as encrypted.

## Network policies (manual MMC)

Create one policy per approved AD security group, with Wireless IEEE 802.11 NAS Port Type as a condition. Explicitly order policies for users in multiple groups; default deny. In the pilot, select PEAP with the CA-issued server certificate and the inner method EAP-MSCHAPv2. Do not enable weaker alternative methods simply to accommodate a failed connection. Configure the user's dial-in permission behavior according to the approved policy.

Under Settings → RADIUS Attributes → Standard, add the following:

| Attribute | Example |
|---|---|
| Tunnel-Type | VLAN (13) |
| Tunnel-Medium-Type | IEEE-802 (6) |
| Tunnel-Pvt-Group-ID | `201` (VLAN identifier as a string) |

Use the second lab group with VLAN 202; check policy precedence and intentional disabled policies. Use unique secrets wherever supported by the authenticator configuration; if a profile shares a secret across APs, scope and rotate it as a group. Do not store it in commands or public examples.

## Observability and backup

```powershell
Get-Service IAS
Get-NpsRadiusClient | Select-Object Name,Address,Enabled
Get-NetUDPEndpoint -LocalPort 1812,1813
# English-language Windows: verify audit policy before changing it.
auditpol /get /subcategory:"Network Policy Server"
```

Enable success/failure auditing through approved policy and configure local accounting with access restriction, rotation and retention. Use [09-Get-NpsEvents.ps1](../powershell/09-Get-NpsEvents.ps1) for event correlation. NPS exports can contain secrets; encrypt, restrict and store off-host, never commit them. Test restore in an isolated environment. See [incident report](../incidents/IR-001-radius-client-address.md).

**Gate:** known AP, correct secret, CA-issued PEAP certificate, successful Event 6272, correct selected group policy, assigned VLAN and DHCP address. Test negative authentication separately without triggering account lockout.
