param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Account
)

$ErrorActionPreference = 'Stop'
$events = @(Import-Csv -LiteralPath $Path)
if ($events.Count -eq 0) { throw 'Expected at least one event.' }
foreach ($field in 'TimeUtc', 'EventId', 'Account', 'Computer', 'SourceIp') {
    if ($field -notin $events[0].PSObject.Properties.Name) { throw "Missing column: $field" }
}

$outcomes = @{ '4624' = 'Success'; '4625' = 'Failure' }
$timeline = foreach ($event in $events) {
    if ($Account -and $event.Account -ne $Account) { continue }
    if (-not $outcomes.ContainsKey($event.EventId)) { throw "Unsupported event ID: $($event.EventId)" }
    # Fixed-width UTC timestamps sort chronologically once their format is validated.
    $null = [datetime]::ParseExact($event.TimeUtc, "yyyy-MM-dd'T'HH:mm:ss'Z'", [cultureinfo]::InvariantCulture)
    [pscustomobject]@{
        TimeUtc = $event.TimeUtc
        Account = $event.Account
        Outcome = $outcomes[$event.EventId]
        EventId = $event.EventId
        Computer = $event.Computer
        SourceIp = $event.SourceIp
    }
}
$timeline | Sort-Object TimeUtc
