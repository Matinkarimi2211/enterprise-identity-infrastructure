# Change; designated NEW domain-joined Server Core lab VM only.
# CA publication and template ACL configuration are separate mandatory gates.
#Requires -RunAsAdministrator
#Requires -Modules ServerManager
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param([Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9][A-Za-z0-9-]{2,62}$')][string]$CAName)
$ErrorActionPreference = 'Stop'
if (-not (Get-CimInstance Win32_ComputerSystem).PartOfDomain) {
    throw 'Domain join required.'
}
if ((Get-WindowsFeature ADCS-Cert-Authority).Installed -or
    (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration')) {
    throw 'CA role/configuration already exists. Refusing to modify it.'
}
$policy = Join-Path $env:windir 'CAPolicy.inf'
if (Test-Path $policy) { throw 'CAPolicy.inf exists; review manually.' }
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Install lab Enterprise Root CA $CAName")) {
    @'
[Version]
Signature="$Windows NT$"
[Certsrv_Server]
LoadDefaultTemplates=0
AlternateSignatureAlgorithm=0
'@ | Set-Content -LiteralPath $policy -Encoding ascii
    $result = Install-WindowsFeature ADCS-Cert-Authority -IncludeManagementTools
    if (-not $result.Success) { throw 'Role installation failed.' }
    if ($result.RestartNeeded -eq 'Yes') {
        throw 'Role installation requires reboot. Review and finish CA configuration manually after reboot.'
    }
    Import-Module ADCSDeployment
    Install-AdcsCertificationAuthority -CAType EnterpriseRootCA -CACommonName $CAName `
        -CryptoProviderName 'RSA#Microsoft Software Key Storage Provider' `
        -KeyLength 4096 -HashAlgorithmName SHA256 -ValidityPeriod Years -ValidityPeriodUnits 10
    Get-Service CertSvc
    Write-Warning 'Configure and verify CDP/AIA, CRLs, backups and reviewed template ACLs before issuing any service certificates.'
}
