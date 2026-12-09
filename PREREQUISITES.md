# Prerequisites and deployment gates

Use a disposable lab or an approved maintenance window. The guide assumes a functioning AD domain; it does not create a new forest.

| Role | Requirements |
|---|---|
| Directory | AD DS, healthy replication/DNS/time, authorized AD and GPO administration |
| CA | Dedicated domain-joined Windows Server 2025 Core VM; supported crypto provider, controlled admin access, recovery plan and CA key protection |
| NPS | Separate domain-joined Windows Server 2025 **Desktop Experience** VM; stable address, RADIUS-capable APs |
| Password portal | Separate Ubuntu server, Docker Engine and Compose, internal DNS, trusted CA bundle, HTTPS key/certificate, approved private image source |
| UniFi controller | Separate self-hosted management deployment, persistent application and database storage, compatible release matrix, stable DNS/address |
| Client access | Supported WPA3 Enterprise/802.1X clients, trusted CA and expected RADIUS server DNS name |
| Network | Tagged VLANs, gateway and DHCP per VLAN, approved routing and access policy; verified AP management address reservation |

Sizing depends on load and product releases. NPS is not available on Server Core; AD CS Certification Authority is available. The project uses one online enterprise root CA; assess a two-tier offline-root design for higher-assurance environments.

## Ordered gates

1. Inventory, stable addresses, DNS, NTP, backups, out-of-band access and rollback plan.
2. AD group and access policy approval, dedicated test identities, least-privilege administration.
3. CA design approval **before issuance**: name, key protection, templates, AIA/CDP reachability, revocation and renewal procedures.
4. Verify trust chain and server names for DC, NPS and web portal before using real credentials.
5. Verify portal change-only operation and audit logging; no password reset delegation.
6. Configure AP management reservations, NPS clients and policies. Verify the tagged path before enabling enterprise SSID on pilot APs.
7. Complete the [acceptance matrix](validation/acceptance.md) before broad rollout.

Access paths: AP to NPS UDP 1812/1813; domain services per Microsoft AD networking requirements; SSP to DC TCP 636; users to portal TCP 443; management access only from authorized administration networks. Controller adoption, inform, database and management flows depend on the selected distribution. Do not expose RADIUS, LDAPS, CA administration or database ports publicly. Required flows are not a complete firewall ruleset.

See [lab plan](docs/00-lab-plan.md) and [references](docs/references.md).
