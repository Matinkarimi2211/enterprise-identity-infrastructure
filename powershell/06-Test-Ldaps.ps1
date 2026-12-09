# Read-only TLS probe. Uses native trust, hostname and revocation validation.
# Does not perform LDAP bind or password change.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Server, [int]$Port=636)
$ErrorActionPreference = 'Stop'
$tcp = New-Object System.Net.Sockets.TcpClient
$ssl = $null
try {
    $connect = $tcp.ConnectAsync($Server, $Port)
    if (-not $connect.Wait(10000)) { throw 'TCP connection timed out.' }
    $tcp.ReceiveTimeout = 10000
    $tcp.SendTimeout = 10000
    $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false)
    $clientCerts = New-Object System.Security.Cryptography.X509Certificates.X509CertificateCollection
    $ssl.AuthenticateAsClient($Server, $clientCerts, [System.Security.Authentication.SslProtocols]::None, $true)
    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($ssl.RemoteCertificate)
    try {
        [pscustomobject]@{
            Server = $Server; Protocol = $ssl.SslProtocol; Subject = $cert.Subject
            Issuer = $cert.Issuer; Expires = $cert.NotAfter; Thumbprint = $cert.Thumbprint
            Validation = 'Native TLS validation passed'
        }
    } finally { $cert.Dispose() }
} finally {
    if ($null -ne $ssl) { $ssl.Dispose() }
    $tcp.Dispose()
}
