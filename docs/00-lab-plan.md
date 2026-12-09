# Illustrative lab inventory

All names and addresses below are fictional; RFC 5737 documentation addresses are deliberately non-production placeholders. Adapt to an isolated lab with valid addressing and DNS. Use an owned DNS suffix for real installations.

| Role | FQDN / label | Example address |
|---|---|---|
| Directory | dc01.corp.example | 192.0.2.10 |
| Enterprise CA | ca01.corp.example | 192.0.2.20 |
| NPS | nps01.corp.example | 192.0.2.30 |
| Password portal | password.corp.example | 192.0.2.40 |
| Controller | unifi.corp.example | 192.0.2.50 |
| AP 1 | LAB-AP-01 | 192.0.2.61 |
| AP 2 | LAB-AP-02 | 192.0.2.62 |

Example domain: `corp.example`; base DN: `DC=corp,DC=example`. Example OU: `OU=LabIdentity,DC=corp,DC=example`. Example groups: `wifi-lab-a`, `wifi-lab-b`; lab VLAN IDs 201 and 202. Example SSID: `CORP-LAB`. Use dedicated non-admin test identities and never reuse a production password in a lab. The public examples deliberately omit the real department-to-VLAN mapping.

Use DNS names, not raw IPs, for certificate-authenticated services. Document the expected server names and validate the trust anchor independently. AP addresses must be stable and individually verified before enrollment into NPS.
