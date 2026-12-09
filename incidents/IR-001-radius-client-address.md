# IR-001 | Intermittent enterprise wireless authentication

**Status:** connectivity restored; broader sleep/wake and roaming regression not yet evidenced.

## Symptom and investigation

A Windows endpoint intermittently failed to rejoin the new enterprise SSID after sleep, while the legacy personal-mode network remained usable. Removing the profile and restarting WLAN AutoConfig did not resolve the observed failure. Both networks used WPA3; only the enterprise network required 802.1X.

Client WLAN-AutoConfig logs reported Event 12014 with `Onex Auth Timeout`. The NPS System log showed repeated Event 13 during the matching time window, while the selected Security-event query returned no 6272/6273/6274 records. This is consistent with requests discarded before normal user-policy processing. Event 13 specifically identifies a request from an unregistered RADIUS-client address, not a wrong end-user password.

DHCP lease and MAC correlation identified a pilot AP at a new management address. The NPS definition still pointed to the old address. When the client attempted to use that AP, its RADIUS traffic was not recognized. This explains the inconsistent reconnection pattern without attributing the cause to a generic Windows driver or WPA3 bug.

## Sanitized evidence summary

| Evidence | Observation |
|---|---|
| Windows WLAN log | 12014; Onex Auth Timeout |
| NPS System log | 13; invalid RADIUS client address |
| NPS Security query | No matching events in selected window |
| AP inventory / DHCP | New management IP matched the same AP MAC |
| Recovery | User confirmed connectivity restored after NPS service restart following configuration correction |

These are paraphrased observations from real project logs and operator confirmation, not fabricated sample log output. Production addresses, usernames, timestamps and MACs are withheld.

## Remediation

1. Verify the new source address belongs to the intended AP; never blindly authorize unknown RADIUS sources.
2. Make management leases static/reserved on the router. Verify reservations remain bound to the intended devices.
3. Correct the matching NPS client address (keep the existing approved secret unless rotation is needed):

```powershell
Get-NpsRadiusClient | Select-Object Name,Address,Enabled
# Example only: verify name and address before applying.
Set-NpsRadiusClient -Name 'LAB-AP-02' -Address '192.0.2.62'
# During an approved maintenance window:
Restart-Service IAS
Get-Service IAS
```

4. Retry and check new events rather than reading historical failures. Run [09-Get-NpsEvents.ps1](../powershell/09-Get-NpsEvents.ps1). Confirm the authorized VLAN, test each AP, then sleep/wake and roaming.

No WPA3 downgrade, certificate-validation bypass or change to client credential security was required to restore connectivity. The user confirmed recovery; full regression and post-reboot reservation verification remain separate tests.

**Prevention:** treat AP management addresses and NPS client inventory as a shared dependency; reserve before onboarding, validate after changes and monitor Event 13/18. See [Microsoft NPS troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-network-policy-server).
