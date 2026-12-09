# References

Official documentation and upstream component references consulted for platform requirements and example design. Release-specific instructions may change; verify against the exact deployed versions.

- Microsoft: [Roles not in Server Core](https://learn.microsoft.com/en-us/windows-server/administration/server-core/server-core-removed-roles)
- Microsoft: [Install-AdcsCertificationAuthority](https://learn.microsoft.com/en-us/powershell/module/adcsdeployment/install-adcscertificationauthority?view=windowsserver2025-ps)
- Microsoft: [NPS certificate requirements](https://learn.microsoft.com/en-us/windows-server/networking/technologies/nps/nps-manage-cert-requirements)
- Microsoft: [NPS certificate lifecycle](https://learn.microsoft.com/en-us/windows-server/networking/technologies/nps/nps-manage-certificates)
- Microsoft: [Register NPS in AD](https://learn.microsoft.com/en-us/windows-server/networking/technologies/nps/nps-manage-register)
- Microsoft: [Configure RADIUS clients](https://learn.microsoft.com/en-us/windows-server/networking/technologies/nps/nps-radius-clients-configure)
- Microsoft: [New-NpsRadiusClient](https://learn.microsoft.com/en-us/powershell/module/nps/new-npsradiusclient?view=windowsserver2025-ps), [Set-NpsRadiusClient](https://learn.microsoft.com/en-us/powershell/module/nps/set-npsradiusclient?view=windowsserver2025-ps)
- Microsoft: [NPS troubleshooting and Event 13](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-network-policy-server)
- Microsoft: [Certificate requirements for EAP-TLS](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/certificate-requirements-eap-tls-peap), [GPO certificate auto-enrollment](https://learn.microsoft.com/en-us/windows-server/networking/core-network-guide/cncg/server-certs/configure-server-certificate-auto-enrollment)
- Microsoft: [SCEP certificate profiles and strong mapping](https://learn.microsoft.com/en-us/intune/intune-service/protect/certificates-profile-scep), [PKCS certificate profiles](https://learn.microsoft.com/intune/device-configuration/certificates/pkcs-profiles)
- Apple: [Enterprise Wi-Fi and EAP support](https://support.apple.com/en-gb/guide/deployment/dep3b0448c58/web)
- Google: [Android managed Wi-Fi configuration](https://developers.google.com/android/management/configure-networks)
- NetworkManager: [802.1X settings](https://www.networkmanager.dev/docs/api/latest/nm-settings-nmcli.html)
- Ubiquiti: [RADIUS profile and assigned VLANs](https://help.ui.com/hc/en-us/articles/360015268353-Configuring-a-RADIUS-Server-in-UniFi), [self-hosting](https://help.ui.com/hc/en-us/articles/34210126298775-Self-Hosting-UniFi)
- LTB: [Self Service Password](https://github.com/ltb-project/self-service-password), [LDAP configuration](https://self-service-password.readthedocs.io/en/latest/config_ldap.html), [general parameters](https://self-service-password.readthedocs.io/en/latest/config_general.html)
- LinuxServer.io: [containerized UniFi Network Application](https://docs.linuxserver.io/images/docker-unifi-network-application/) (third-party packaging, alternative lab pattern)
