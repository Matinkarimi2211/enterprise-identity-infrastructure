# Pester 3.4+; static checks only. Does not execute deployment scripts.
$root = Split-Path -Parent $PSScriptRoot
Describe 'Portfolio PowerShell safety checks' {
    It 'contains the nine documented example scripts' {
        @(Get-ChildItem (Join-Path $root 'powershell') -Filter '*.ps1' -File).Count | Should Be 9
    }
    It 'parses every example without syntax errors' {
        foreach ($file in Get-ChildItem (Join-Path $root 'powershell') -Filter '*.ps1' -File) {
            $tokens = $null; $errors = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
            @($errors).Count | Should Be 0
        }
    }
    It 'declares ShouldProcess in all change examples' {
        foreach ($name in @('02-New-LabGroups.ps1','03-Install-LabCA.ps1','07-Install-NPS.ps1','08-New-RadiusClient.ps1')) {
            $source = Get-Content -Raw (Join-Path $root "powershell/$name")
            $source | Should Match 'SupportsShouldProcess'
            $source | Should Match '\$PSCmdlet\.ShouldProcess\('
        }
    }
    It 'uses native TLS validation with online revocation in the LDAPS probe' {
        $source = Get-Content -Raw (Join-Path $root 'powershell/06-Test-Ldaps.ps1')
        $source | Should Match 'AuthenticateAsClient\(\$Server, \$clientCerts, \[System.Security.Authentication.SslProtocols\]::None, \$true\)'
        $source | Should Not Match 'RemoteCertificateValidationCallback|ServerCertificateValidationCallback'
    }
    It 'prompts securely rather than embedding a RADIUS secret' {
        $source = Get-Content -Raw (Join-Path $root 'powershell/08-New-RadiusClient.ps1')
        $source | Should Match 'Read-Host.+-AsSecureString'
        $source | Should Match 'ZeroFreeBSTR'
        $source | Should Match '-SharedSecret \$plain'
    }
}
