# Windows sign-in investigation

Three failed sign-ins and one success appear on a fictional file server. Did they belong to the same account? This PowerShell exercise turns an out-of-order CSV into a timeline and keeps the account, source address, and destination beside each event.

## Reproduce the timeline

Download the repository and run these commands in PowerShell from its directory. The CSV contains five hand-written events in a simplified schema.

```powershell
.\Get-SignInTimeline.ps1 -Path .\events.csv
.\Get-SignInTimeline.ps1 -Path .\events.csv -Account demo.river
```

## What happened

| Time (UTC), Dec 1, 2026 | Account | Event | Outcome | Source | Destination |
| --- | --- | --- | --- | --- | --- |
| 09:14:02 | demo.river | 4625 | Failure | 192.0.2.18 | FILES-01 |
| 09:14:20 | demo.river | 4625 | Failure | 192.0.2.18 | FILES-01 |
| 09:14:31 | demo.lee | 4624 | Success | 192.0.2.42 | FILES-01 |
| 09:14:49 | demo.river | 4625 | Failure | 192.0.2.18 | FILES-01 |
| 09:15:07 | demo.river | 4624 | Success | 192.0.2.18 | FILES-01 |

## What the log establishes

River's three failures and subsequent success share an account, source address, and destination. The sequence spans 65 seconds. Lee also signed in successfully between River's second and third attempts. Grouping by server and time alone would incorrectly associate Lee's success with River's failures.

## What to check next

The identity of the person or process making River's attempts is still open. A mistyped password is one explanation. Someone else using the account is another.

1. Look up which device held 192.0.2.18 at 09:15 UTC and whether River normally uses it. Use the assignment at the event time because addresses can change.
2. Inspect the original failure events for the logon type and failure details. A background service using an old credential would prompt a different follow-up from an interactive sign-in.
3. Ask River whether they recognize the activity and review the successful session's subsequent activity on FILES-01. Record which evidence supports the explanation and which questions remain open.

## Second case: two accounts, one source address

On December 2, FILES-01 recorded three events from 192.0.2.18. A reviewer asks whether River eventually signed in. Run the full timeline, then filter it to River.

```powershell
.\Get-SignInTimeline.ps1 -Path .\shared-address.csv
.\Get-SignInTimeline.ps1 -Path .\shared-address.csv -Account demo.river
```

| UTC | Account | Outcome |
| --- | --- | --- |
| 08:05:10 | demo.river | Failure |
| 08:05:33 | demo.lee | Success |
| 08:05:54 | demo.river | Failure |

Group the first and last rows to review River's attempts. Both failed. The only success belongs to Lee. The shared address could represent a shared workstation or several devices behind a gateway.

To distinguish those possibilities, check which device or gateway held the address at 08:05 UTC. If it was a gateway, look for connection records that identify the originating devices. If it was a workstation, compare its local session records with the server timestamps and ask the account holders what they recognize. Until then, the person behind each attempt remains unknown.
