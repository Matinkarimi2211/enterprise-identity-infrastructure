# 06 | Self-hosted UniFi management in Docker

The initial implementation uses a Docker-hosted UniFi Network application to manage APs and configure the enterprise SSID. It is separate from the password portal and Windows authentication roles.

The exact deployed container image, database version and complete Compose configuration are not available in the evidence used for this public guide. [Container example](../docker/unifi-controller/README.md) is a documented alternative lab pattern, not a reconstruction of the actual production deployment. Ubiquiti now identifies UniFi OS Server as its preferred self-hosted platform; review the supported installation model and version-specific requirements before choosing a distribution.

For a compatible container deployment, provide persistent controller configuration and supported database storage, a private database network, authenticated database access, version-pinned images and protected management interfaces. Verify management TLS rather than accepting a permanent untrusted certificate. Configure the inform hostname/address so that APs can reach the host outside the container network. Verify adoption, config provisioning, backup and restoration. Do not expose database, discovery or management services to the public internet.

The **external RADIUS profile** points to NPS. Enable wireless RADIUS-assigned VLANs. The AP sends authentication/accounting traffic to NPS; the UniFi controller manages configuration and is not the RADIUS identity store in this design. See [wireless integration](07-wireless-integration.md).
