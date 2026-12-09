# Enterprise Identity Infrastructure

**Windows Server Core · Active Directory · NPS · PKI · LDAPS · Docker · WPA3 Enterprise**

> A real-world engineering case study and a practical, sanitized implementation guide. Initial deployment operational; examples require lab validation before production use.

## Why this project exists

Moving from shared wireless credentials to individual corporate identities involves more than configuring an access point. The project integrates Windows identity services, an internal public key infrastructure, a Linux-hosted password-change application and a self-hosted wireless management platform.

The central engineering decision was to build a dedicated Enterprise CA on **Windows Server 2025 Core**, then use its trust chain across three distinct services: PEAP server authentication on NPS, LDAPS on the domain controller, and HTTPS on the password portal. The portal runs in Docker on Ubuntu and changes passwords directly in Active Directory over validated LDAPS. The UniFi Network controller was also self-hosted in Docker.

## Architecture at a glance

```mermaid
flowchart LR
  Client[Employee device] <-->|802.1X / EAPOL| AP[UniFi AP]
  AP <-->|RADIUS / PEAP| NPS[Windows NPS]
  NPS <-->|Identity and group policy| AD[Active Directory]
  CA[AD CS on Server Core] -.->|Server certificate| NPS
  CA -.->|LDAPS certificate| AD
  CA -.->|HTTPS certificate| SSP[SSP on Ubuntu / Docker]
  Client -->|HTTPS| SSP
  SSP <-->|LDAPS 636| AD
  Controller[UniFi Network / Docker] -.->|AP management| AP
  AP <-->|Tagged client traffic| SW[Cisco switching]
  SW <-->|802.1Q| Router[MikroTik / DHCP / routing]
```

The diagram is logical, not a physical wiring map. PEAP's TLS tunnel terminates at NPS. The AP is the RADIUS client; the controller is the management plane. RADIUS in the case study uses UDP, not RadSec. The CA issues certificates; it is not an inline authentication proxy.

## What was implemented

| Area | Case study implementation |
|---|---|
| PKI | Dedicated Enterprise Root CA, Windows Server 2025 Core, remote RSAT and PowerShell administration |
| Identity | Existing AD DS, departmental security groups, centralized password policy |
| AAA | Domain-joined Windows Server 2025 Desktop Experience, NPS, PEAP-MSCHAPv2, policy-based VLAN attributes and audit events |
| Cross-platform password management | LTB Self-Service Password on Ubuntu / Docker Compose, HTTPS, LDAPS certificate trust, change-only operation, least-privilege search account, rate limiting, audit logging |
| Network management | Self-hosted UniFi Network application in Docker, external RADIUS integration |
| Network access | WPA3 Enterprise pilot on selected APs; departmental VLANs and DHCP scopes, foundation for security segmentation |
| Operations | PowerShell-driven deployment and verification, Bash and device CLI, staged migration, log correlation and incident recovery |

## Implementation path

| Step | Guide | Supporting examples |
|---|---|---|
| 0 | [Prerequisites](PREREQUISITES.md) | [Lab naming and addressing](docs/00-lab-plan.md) |
| 1 | [Directory preparation](docs/01-active-directory.md) | [AD inspection](powershell/01-Inspect-Directory.ps1), [lab group creation](powershell/02-New-LabGroups.ps1) |
| 2 | [Server Core PKI](docs/02-server-core-pki.md) | [CA install](powershell/03-Install-LabCA.ps1), [PKI inspection](powershell/04-Inspect-PKI.ps1), [public root export](powershell/05-Export-PublicRoot.ps1) |
| 3 | [LDAPS and certificate issuance](docs/03-ldaps-and-certificates.md) | [LDAPS validation](powershell/06-Test-Ldaps.ps1) |
| 4 | [NPS and RADIUS](docs/04-nps-radius.md) | [Role installation](powershell/07-Install-NPS.ps1), [RADIUS client registration](powershell/08-New-RadiusClient.ps1), [event diagnostics](powershell/09-Get-NpsEvents.ps1) |
| 5 | [Dockerized password portal](docs/05-password-management.md) | [SSP deployment examples](docker/self-service-password/README.md) |
| 6 | [Dockerized UniFi controller](docs/06-unifi-controller.md) | [Controller deployment notes](docker/unifi-controller/README.md) |
| 7 | [Wireless and VLAN integration](docs/07-wireless-integration.md) | [End-to-end tests](validation/acceptance.md) |

Read the [architecture and design decisions](docs/architecture-decisions.md), [EAP-TLS adoption option](docs/eap-tls-option.md), and [operational incident](incidents/IR-001-radius-client-address.md) for the reasoning behind the implementation.

## An opportunity for certificate-based authentication

This architecture also provides a practical foundation for EAP-TLS. Organizations with predominantly domain-joined Windows endpoints can use AD CS, Group Policy and certificate auto-enrollment to reduce manual enrollment. EAP-TLS is also feasible across macOS, iOS/iPadOS, Android and Linux with suitable certificate provisioning, identity mapping and lifecycle controls. See the [technical adoption note](docs/eap-tls-option.md). EAP-TLS is an optional extension, not a feature validated in this case study.

## Validated outcomes

- Successful NPS authentication with AD group-based policy selection and correct DHCP allocation for a pilot user.
- CA-issued certificates in use for LDAPS, NPS and portal HTTPS.
- Successful AD password changes through the portal; application audit records observed.
- Connectivity restored after identifying an AP management IP change and correcting its NPS registration.

Not all client platforms, departmental policies or roaming scenarios have completed acceptance testing. The VLAN design establishes the foundation for security segmentation; additional enforcement is a separate implementation stage. See the [acceptance matrix](validation/acceptance.md).

## Safety and reproducibility

This is not a production configuration dump or a one-click deployment. Hostnames, groups, addresses and example commands are illustrative. Scripts are separated into inspection and change operations; the latter require explicit invocation and authorization. Some certificate-template, NPS policy and UniFi settings require manual console work. No live infrastructure was changed to produce this repository.

Read [SECURITY.md](SECURITY.md), [example review notes](validation/review.md) and [references](docs/references.md) before deployment.
