# Architecture and decisions

## Trust, authentication and management are different planes

```mermaid
sequenceDiagram
  participant C as Endpoint
  participant A as AP / Authenticator
  participant N as NPS
  participant D as AD DS
  participant G as DHCP gateway
  C->>A: Start 802.1X / EAPOL
  A->>N: RADIUS Access-Request (EAP)
  N-->>C: PEAP TLS handshake via AP
  Note over C,N: Validate CA chain and expected NPS name
  C->>N: Inner MSCHAPv2 exchange via AP inside TLS
  N->>D: Validate user and evaluate group membership
  D-->>N: Identity / group result
  N-->>A: Access-Accept + VLAN attributes
  A-->>C: Authorized wireless session
  C->>G: DHCP over assigned tagged VLAN
  G-->>C: Address, gateway, DNS
```

Arrows involving the endpoint and NPS are logical EAP messages relayed by the AP, not direct IP sessions. Normal traffic starts after authentication. The controller handles AP configuration; it is not the RADIUS endpoint in this topology.

```mermaid
flowchart TB
  R[Enterprise Root CA] -->|Issues| N[NPS server certificate]
  R -->|Issues| D[DC server certificate]
  R -->|Issues| W[Portal HTTPS certificate]
  N -.->|Trusted by endpoint| E[Wi-Fi supplicant]
  D -.->|Trusted by LDAP library| S[SSP container]
  W -.->|Trusted by browser| B[Employee browser]
  B -->|HTTPS| S
  S -->|LDAPS| D
```

The public root is distributed; the CA signing key stays under CA administration. The DC's certificate is automatically enrolled; the NPS certificate is explicitly selected in policy; portal certificate enrollment uses a CSR generated on the application host. Renewals must be planned separately. Server certificates do not make PEAP equivalent to EAP-TLS.

## ADR-001: Dedicated CA on Server Core

**Decision:** single-tier online Enterprise Root CA on Server Core, separate from NPS. **Rationale:** minimal dedicated role, remote administration and integration with domain certificate templates. **Trade-off:** the online root has a larger exposure than an offline-root hierarchy. Protect the CA, restrict template enrollment, monitor issuance, keep recoverable encrypted backups and evaluate a two-tier hierarchy where appropriate. Avoid unnecessary enrollment web endpoints.

## ADR-002: PEAP for initial mixed-client deployment

**Decision:** password-based PEAP-MSCHAPv2 inside a server-authenticated TLS tunnel for the pilot. **Trade-off:** correct CA and server-name validation is essential; password-based inner authentication has inherent limitations and Credential Guard can prevent use of Windows sign-in credentials for SSO. Never disable Credential Guard or certificate validation to make Wi-Fi connect. [EAP-TLS](eap-tls-option.md) is a strong alternative where certificate provisioning is available.

## ADR-003: Password change, not password reset

**Decision:** run an internal Dockerized portal and require the current password. AD remains authoritative. **Trade-off:** forgotten-password recovery is a separate support process; no mail/SMS/security-question reset or elevated reset account is needed for routine changes. Use a narrowly scoped, non-privileged directory search account if necessary.

## ADR-004: Separate application hosting and management

**Decision:** self-host SSP and UniFi on Linux/Docker, distinct from the Windows CA and NPS roles. Pin reviewed images, persist application state and use controlled network access. **Trade-off:** container hosting introduces dependency, update, backup and database management responsibilities. Self-hosted is not equivalent to automatically secure.

## ADR-005: Phased wireless migration

**Decision:** retain the legacy network during a pilot on selected APs; group-based VLAN assignments establish the foundation for security segmentation. **Trade-off:** overlapping group membership requires explicit NPS policy precedence, and VLAN separation is not itself a firewall policy. Do not remove the legacy access path until device onboarding and regression tests pass.
