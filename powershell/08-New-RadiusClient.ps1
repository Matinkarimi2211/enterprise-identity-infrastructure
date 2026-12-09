# Change; run on NPS. Verify the AP inventory and reserve its address first.
#Requires -RunAsAdministrator
#Requires -Modules NPS
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$Name,[Parameter(Mandatory)][ipaddress]$Address)
$ErrorActionPreference = 'Stop'
if ($Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) { throw 'This example accepts IPv4 only.' }
$existing = Get-NpsRadiusClient | Where-Object { $_.Name -eq $Name -or $_.Address -eq $Address.ToString() }
if ($existing) { throw 'Matching name or address already exists. Review it manually.' }
if ($PSCmdlet.ShouldProcess("$Name ($Address)", 'Register verified RADIUS client')) {
    $secure = Read-Host 'Enter the approved AP RADIUS shared secret' -AsSecureString
    if ($secure.Length -lt 24) { $secure.Dispose(); throw 'Use a reviewed, high-entropy secret of at least 24 characters in this example.' }
    $ptr = [IntPtr]::Zero
    try {
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
        $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
        New-NpsRadiusClient -Name $Name -Address $Address.ToString() `
            -AuthAttributeRequired $true -SharedSecret $plain | Out-Null
    } finally {
        if ($ptr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
        Remove-Variable plain -ErrorAction SilentlyContinue
        $secure.Dispose()
    }
    Get-NpsRadiusClient | Select-Object Name,Address,Enabled
    Write-Warning 'Schedule Restart-Service IAS in an approved window; re-test authentication.'
}
