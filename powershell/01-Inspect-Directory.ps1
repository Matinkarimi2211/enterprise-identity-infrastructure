# Read-only; Windows PowerShell 5.1 + ActiveDirectory module (authorized admin host).
# Output may contain internal data: retain privately.
#Requires -Modules ActiveDirectory
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Get-ADDomain | Select-Object DNSRoot, DistinguishedName, PDCEmulator
Get-ADDefaultDomainPasswordPolicy
Get-ADFineGrainedPasswordPolicy -Filter * | Select-Object Name, Precedence
w32tm /query /source
if ($LASTEXITCODE -ne 0) { throw 'Time source query failed.' }
