# Export only the explicitly selected public trust anchor; no PFX or private key.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Fa-f0-9]{40}$')][string]$Thumbprint,
    [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $OutputPath) { throw 'Output already exists.' }
if ([IO.Path]::GetExtension($OutputPath) -ne '.cer') { throw 'Use a .cer output file.' }
$cert = Get-Item -LiteralPath "Cert:\LocalMachine\Root\$Thumbprint"
if ($cert.Subject -ne $cert.Issuer) { throw 'Selected certificate is not self-issued.' }
$constraints = $cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.19' }
if (-not $constraints -or -not $constraints.CertificateAuthority) { throw 'Selected certificate is not a CA.' }
Export-Certificate -Cert $cert -FilePath $OutputPath -Type CERT | Out-Null
Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256
Write-Warning 'Verify this fingerprint independently before distributing trust. Do not commit the certificate.'
