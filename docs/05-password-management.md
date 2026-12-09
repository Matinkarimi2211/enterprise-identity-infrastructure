# 05 | Dockerized self-service password management

The case study deployed LTB Self-Service Password (SSP) on a dedicated Ubuntu host using Docker Compose. This is a password **change** service: the user knows the current AD password. It is not a forgotten-password reset or password vault.

```mermaid
sequenceDiagram
 participant U as Employee browser
 participant P as SSP container / HTTPS
 participant D as AD domain controller
 U->>P: HTTPS: current and new password
 Note over U,P: Validate portal DNS and CA trust
 P->>D: LDAPS: locate user within approved OU
 Note over P,D: Validate DC DNS and CA trust
 P->>D: Verify current credentials and request password change
 D-->>P: AD password policy result
 P-->>U: Success or policy error
 Note over P: Audit outcome, never log passwords
```

The search account is non-privileged; password modification uses the user's credentials. Disable mail, SMS and security-question reset features and any manager-assisted expired-password/reset or account-unlock operation not explicitly approved. A user who cannot authenticate requires a separate controlled recovery workflow. AD remains authoritative for password rules.

1. Build the Ubuntu/Docker host with internal DNS, stable address, updates and approved management access. Select a reviewed SSP release and pin its image digest; the implementation used the 1.8 series. Do not assume this release is the latest or free of vulnerabilities.
2. Generate the portal key locally and obtain the [HTTPS certificate](03-ldaps-and-certificates.md). Export only the public CA trust bundle for LDAPS. Keep the two certificate roles distinct.
3. Use the [container example](../docker/self-service-password/README.md) to mount configuration, CA trust and HTTPS files. Verify the image-specific Apache configuration and HTTPS listener before enabling access. No public HTTP endpoint.
4. Configure `ldaps://` with explicit DNS identity and strict CA validation inside the actual container. Scope the LDAP lookup to the approved user OU, use current release parameter names, align UI password feedback with AD policy. Do not grant the service account privileged reset rights.
5. Restrict HTTPS access to approved internal networks and VPN paths. Docker-published ports can bypass some host firewall front ends: validate the effective forwarding policy and application-level access controls, including IPv6 where applicable. Use rate limiting and CAPTCHA where appropriate; verify both in effective application settings. Restrict access to logs and credential files.
6. Preserve real source IPs where possible. If using a reverse proxy instead of direct TLS, trust forwarded headers only from an explicitly trusted proxy; strip spoofed client-supplied headers. Test the application's actual audit record, not just web server access logs. NAT may change the observed source.

**Gate:** strict HTTPS and LDAPS, successful change of a test account, old password fails and new password succeeds, audit outcome recorded without secrets, unauthorized source denied, reset functions unavailable. Verify after container recreation and host restart.
