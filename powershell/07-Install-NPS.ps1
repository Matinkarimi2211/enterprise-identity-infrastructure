# Change; domain-joined Windows Server Desktop Experience only.
#Requires -RunAsAdministrator
#Requires -Modules ServerManager
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param()
$ErrorActionPreference = 'Stop'
if (-not (Get-CimInstance Win32_ComputerSystem).PartOfDomain) { throw 'Domain join required.' }
if ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').InstallationType -eq 'Server Core') {
    throw 'NPS requires Desktop Experience.'
}
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Install NPAS/NPS role')) {
    $result = Install-WindowsFeature NPAS -IncludeManagementTools
    if (-not $result.Success) { throw 'NPS role installation failed.' }
    $result | Select-Object Success, RestartNeeded
    Get-Service IAS
    Write-Warning 'Register NPS in Active Directory, enroll its CA certificate, and configure policy in nps.msc.'
}
