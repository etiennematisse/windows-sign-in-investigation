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
