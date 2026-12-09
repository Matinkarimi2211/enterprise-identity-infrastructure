# An opportunity for EAP-TLS

Organizations implementing this architecture can seriously consider EAP-TLS, especially where employee devices are domain-joined Windows systems. Instead of PEAP-MSCHAPv2's inner password-based exchange, EAP-TLS uses mutual certificate authentication: clients validate the RADIUS server, and NPS validates a client certificate and maps it to an authorized identity. Existing AD CS, NPS, RADIUS-enabled access points and VLAN policies provide a useful starting point; NPS policies and client profiles still need the EAP-TLS method configured and tested. EAP-TLS is not restricted to Windows and is not a prerequisite for the case study.

| Environment | Practical enrollment and deployment approach |
|---|---|
| Domain-joined Windows | AD CS user/computer Client Authentication templates, controlled enrollment ACLs, Group Policy auto-enrollment and managed 802.1X WLAN profiles |
| macOS / iOS / iPadOS | Managed Wi-Fi configuration profiles plus device/user identity certificates, typically SCEP or PKCS through MDM |
| Android | Managed Android Enterprise Wi-Fi configuration and per-device/user certificate provisioning through EMM/MDM |
| Linux | Managed NetworkManager or wpa_supplicant profiles, trusted CA, expected server DNS name and a securely provisioned client certificate/key |
| BYOD | Authenticated enrollment workflow, unique credentials and lifecycle management; manual provisioning for small pilots or MDM/EMM at scale |

Requirements are not identical on every OS, and some legacy or unmanaged endpoints lack suitable EAP-TLS support. Test each model/OS. Use a dedicated test policy/SSID and a viable onboarding network before broader adoption.

For user-based departmental VLAN assignment, use a certificate mapped to the user account; a computer certificate identifies the device instead and needs a different authorization design. Configure the appropriate Client Authentication EKU, a trusted certificate chain, secure/private-key protection and strong AD certificate mapping (SID-backed or another supported strong mapping method; UPN alone is not sufficient in enforced AD certificate mapping scenarios). Verify NPS's revocation checks and CRL availability; ensure clients can validate the server certificate in their pre-authentication context. Plan enrollment, renewal, expiry, lost-device handling, revocation and offboarding. Do not share one client certificate/private key between users or disable certificate checks.

The password portal remains useful for other AD-backed services even when wireless authentication no longer uses the AD password. With managed endpoints, EAP-TLS can make wireless onboarding and reconnects less dependent on password changes. This is an adoption option for readers, not a claim that EAP-TLS was deployed or tested here.

See [Microsoft EAP certificate requirements, strong mapping and OS-specific deployment references](references.md).
