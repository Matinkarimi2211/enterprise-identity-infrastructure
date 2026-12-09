# 07 | Wireless and network integration

The implementation prepared departmental VLANs and corresponding DHCP scopes, Cisco switching with VTP v3 and tagged trunks, and MikroTik routing. These are foundations for security segmentation. This guide deliberately excludes production inter-VLAN firewall implementation details and actual VLAN/port mappings.

## Staging

- Back up router, switches, controller and NPS before changes. Confirm local/out-of-band access and a maintenance window.
- Provision example VLANs 201 and 202, corresponding gateways, DHCP scopes and internal DNS. Verify trunk allowed VLAN lists along the complete AP-to-gateway path; preserve management/native VLAN and existing services. VTP v3 database propagation is not trunk configuration: verify server/client roles, revision and forwarding separately. Never issue a force-primary command in an unverified VTP domain.
- Reserve each AP management address. Confirm it by device inventory and DHCP lease/MAC, then match it to the NPS RADIUS-client entry. Reserve the controller address separately.
- In UniFi, define VLAN networks for the third-party gateway; configure an external RADIUS profile with authentication/accounting endpoints, correct shared secret and RADIUS-assigned VLAN enabled for wireless.
- Create a pilot SSID (`CORP-LAB`) on selected APs with WPA3 Enterprise (standard mode, not the 192-bit mode), required PMF and the external RADIUS profile. Use PEAP-MSCHAPv2 with trusted CA and expected NPS name. Keep legacy connectivity available during validation. Never downgrade security just to resolve an unrelated timeout.
- Connect a test user, check Event 6272 and the selected policy, then verify the IP, DHCP gateway and DNS on the assigned subnet. Check each pilot AP separately, then negative cases, sleep/wake, roaming and device types. Verify unintended fallback to an untagged network cannot grant unauthorized access.

Example read-only diagnostics:

```text
Cisco: show interfaces trunk
Cisco: show vlan brief
Cisco: show vtp status
MikroTik: /ip dhcp-server lease print detail
MikroTik: /interface vlan print
MikroTik: /ip route print
Windows: netsh wlan show interfaces
```

Use vendor documentation and the real design for configuration; do not paste a generic trunk or firewall config onto a production switch/router. The pilot confirmed one user-to-VLAN assignment; do not infer every department or endpoint passed. See [acceptance matrix](../validation/acceptance.md).
