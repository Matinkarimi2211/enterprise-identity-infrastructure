# Acceptance matrix

The case study status and proposed lab acceptance are deliberately separated. "Observed" is evidence of a specific successful operation, not a certification of the entire fleet. The public templates have not been executed against a live lab.

| Test | Case study evidence | Lab acceptance criterion |
|---|---|---|
| CA deployment | Implemented | Dedicated CA healthy; approved templates and publication, encrypted recoverable backup |
| DC LDAPS | Observed TLS validation | Trusted chain, expected name, usable key, correct application-side bind |
| NPS PEAP certificate | Configured | Expected name and chain validated by clients; correct certificate selected in policies |
| AD group policy selection | Observed pilot | NPS 6272 and correct policy for each authorized group |
| Dynamic VLAN / DHCP | Observed pilot | Matching VLAN/subnet/DNS on each AP and for each intended policy |
| Department scopes | Configured | All intended scopes and paths tested; precedence and disabled groups checked |
| SSP HTTPS / LDAPS | Observed successful password change | Browser and LDAP validation, old/new password and policy checks |
| Audit logging | Observed change record | Outcome and expected source IP, no credentials logged; rotation verified |
| Docker access restrictions | Configured; all paths not fully validated | Allowed and denied sources, spoofed headers, IPv4/IPv6 as applicable, restart persistence |
| Controller / AP management | Operational pilot | Adoption, configuration, backup/restore, authorized access |
| RADIUS incident recovery | User confirmed restored connectivity | No new unexpected Event 13; each AP reconnects |
| Sleep/wake and roaming | Regression pending | Repeated reconnect and transition on supported clients |
| Cross-platform trust | Validation incomplete | Each OS/model verifies server name, CA, policy and reconnect behavior |
| CA certificate lifecycle | Planning/partial checks | Renewal, re-selection, CRL availability and isolated recovery exercise |
| Inter-VLAN security enforcement | Separate implementation stage | Approved policy and traffic tests before enforcement claims |
| EAP-TLS | Adoption option only | Unique client identities, strong mapping, revocation and supported endpoint tests |

## Test execution pattern

Record timestamp, test account alias, AP alias, expected result, actual result and reviewer in a private test record. Never publish raw security/audit logs. Test negative authentication with dedicated accounts to avoid lockouts. When troubleshooting, correlate client WLAN events with NPS System and Security events, AP inventory and the client DHCP state. If 6272 is present but no address is obtained, inspect AP VLAN assignment, trunk forwarding and DHCP separately. Maintain a rollback path until all pilot gates pass.
