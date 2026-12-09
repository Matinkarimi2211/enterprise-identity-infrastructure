# 03 | Certificate issuance, trust and LDAPS

## A. Domain controller certificate

Publish the approved DC authentication template (e.g. Kerberos Authentication in an AD CS environment). Configure a narrowly scoped DC GPO: Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies → Certificate Services Client – Auto-Enrollment. Enable enrollment, renewal and template updates. Verify enrollment rather than assuming it completed.

```powershell
# On the designated DC after GPO approval:
gpupdate /force
certutil -pulse
Get-ChildItem Cert:\LocalMachine\My |
    Select-Object Subject,NotAfter,HasPrivateKey,EnhancedKeyUsageList
```

The certificate must have the proper server-authentication purpose, DC DNS identity, usable private key and trusted chain. Inspect the certificate actually presented on TCP 636; multiple eligible certificates can complicate selection. Plan any service restart or rebind with the DC administrator.

## B. Root trust and validation

Export **only** the public CA certificate using [05-Export-PublicRoot.ps1](../powershell/05-Export-PublicRoot.ps1). Verify its SHA-256 fingerprint through an independent trusted channel. Distribute trust through approved GPO/MDM or an authenticated onboarding process; do not accept unexpected prompts.

```powershell
# From a trusted domain workstation:
.\powershell\06-Test-Ldaps.ps1 -Server dc01.corp.example
```

The script uses the normal trust store, expected DNS name and online revocation checks; it never installs a trust bypass. A failed check is a deployment blocker, not a reason to disable validation. Verify revocation availability for the actual client context.

Linux trust test (replace paths with your verified public CA PEM):

```bash
openssl s_client -connect dc01.corp.example:636 \
  -servername dc01.corp.example -verify_hostname dc01.corp.example \
  -CAfile ./root-ca.pem -verify_return_error </dev/null
```

Run from the actual application host/container too. This verifies TLS chain/name and handshake, not LDAP authorization or revocation status by itself. Use `ldapsearch` with the approved CA, `LDAPTLS_REQCERT=demand` and interactive password entry to validate an authorized, read-only bind. The case study's LDAPS endpoint was verified before deploying the portal.

## C. NPS server certificate

Duplicate an appropriate RAS and IAS Servers template. Limit enrollment to the intended NPS computer(s). Include Server Authentication EKU and expected DNS identity. On NPS enroll the certificate in Local Computer / Personal, verify chain, name and private key, then select that certificate in each enabled PEAP network policy. A renewed certificate may need to be explicitly reselected in NPS policies; include this in the renewal runbook. Do not distribute the NPS private key.

### Example template publication and enrollment

Create and review the duplicated template in `certtmpl.msc` before publishing. Use its internal template name (not its display name); grant Enroll only to intended identities and verify the template's EKU and subject-name settings. Run publication on the CA itself with approved CA administration rights:

```powershell
Get-CATemplate | Select-Object Name, DisplayName
# Lab template must already exist and have reviewed ACLs:
Add-CATemplate -Name 'LabNpsServer'
Get-CATemplate | Select-Object Name, DisplayName
```

On the NPS computer, in an elevated PowerShell session with enrollment permission, request the reviewed machine template. This example assumes the template builds the DNS identity from AD and does not require interactive approval or additional subject data:

```powershell
Get-Certificate -Template 'LabNpsServer' -CertStoreLocation 'Cert:\LocalMachine\My'
Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject,DnsNameList,EnhancedKeyUsageList,HasPrivateKey,NotAfter
```

Confirm issuance rather than assuming it succeeded, and select the intended certificate in each PEAP policy. If the template requires approval, use the authorized pending-request workflow. Do not select certificates by expiry alone. Template changes and publication require separate approval and are not automated by the install script.

## D. Portal HTTPS certificate

Use a dedicated restricted Web Server template (server authentication only) whose authorized requesters may supply the application DNS name. Generate the private key and CSR **on the application host**. Example:

```bash
umask 077
openssl req -new -newkey rsa:3072 -nodes \
  -keyout portal.key -out portal.csr \
  -subj '/CN=password.corp.example' \
  -addext 'subjectAltName=DNS:password.corp.example'
```

Keep the key protected and readable only by the approved TLS service. Transfer only the CSR to the authorized enrollment workstation. Submit to the approved CA (example template name, not a default template):

```powershell
certreq -submit -config 'ca01.corp.example\Lab-Root-CA' `
    -attrib 'CertificateTemplate:LabPortalWeb' portal.csr portal.cer
```

Verify approval, SAN, EKU, expiration, chain and that the certificate matches the locally generated key. Convert DER to PEM if needed (`openssl x509 -inform DER -in portal.cer -out portal.crt`). Include intermediate chain certificates if the hierarchy requires them. Mount the service key only in the TLS terminator. Never place CSR, real certs, keys or CA backups in the public repository.

**Gate:** validated TLS to LDAPS, correct NPS certificate in each policy and browser HTTPS trust, correct names and expiry; test renewal and revocation as separate acceptance checks.
