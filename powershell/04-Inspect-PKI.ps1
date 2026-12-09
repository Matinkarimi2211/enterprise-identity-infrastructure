# Read-only; execute locally on CA. Results are private operational data.
#Requires -RunAsAdministrator
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Get-Service CertSvc
foreach ($setting in @('CA\CRLPublicationURLs','CA\CACertPublicationURLs','CA\CRLPeriod','CA\CRLPeriodUnits')) {
    & certutil.exe -getreg $setting
    if ($LASTEXITCODE -ne 0) { throw "certutil failed for $setting" }
}
Get-ChildItem Cert:\LocalMachine\My |
    Select-Object Subject, Issuer, NotAfter, HasPrivateKey, Thumbprint
