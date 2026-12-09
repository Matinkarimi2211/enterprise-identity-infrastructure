# Change; create only two example groups in a pre-existing, approved lab OU.
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$GroupsOU)
$ErrorActionPreference = 'Stop'
Get-ADOrganizationalUnit -Identity $GroupsOU | Out-Null
foreach ($name in @('wifi-lab-a','wifi-lab-b')) {
    if (Get-ADGroup -Filter "SamAccountName -eq '$name'") {
        Write-Warning "Group $name exists. Inspect it; not changing it."
        continue
    }
    if ($PSCmdlet.ShouldProcess("$name in $GroupsOU", 'Create lab security group')) {
        New-ADGroup -Name $name -SamAccountName $name -GroupScope Global `
            -GroupCategory Security -Path $GroupsOU
    }
}
