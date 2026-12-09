# Read-only. Administrator/event-log-reader rights required; output remains private.
[CmdletBinding()]
param([ValidateRange(1,1440)][int]$Minutes=15)
$ErrorActionPreference = 'Stop'
$since = (Get-Date).AddMinutes(-$Minutes)
$filters = @(
    @{LogName='System'; ProviderName='NPS'; StartTime=$since},
    @{LogName='Security'; Id=6272,6273,6274; StartTime=$since}
)
foreach ($filter in $filters) {
    try {
        Get-WinEvent -FilterHashtable $filter -MaxEvents 100 -ErrorAction Stop |
            Select-Object TimeCreated,Id,ProviderName,Message
    } catch {
        if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') {
            Write-Host "No matching $($filter.LogName) events since $since. Verify auditing is enabled."
        } else { throw }
    }
}
