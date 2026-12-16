# Answer key for the first practice loop (full version of Table 2.1)

**Read this only after you have written your own notes and turned the paper over.**

Status: tested in the author's lab on 2026-12-15 (Windows 11 Enterprise Evaluation 26H2 target, Sysmon 15.31, Hayabusa 4.3.1 with the rules downloaded on 2026-12-13) and on 2026-12-13 (Windows 10 Home 22H2, Sysmon 15.22): all four planted actions showed under the rule names and levels below. The event IDs and defaults were checked against Microsoft's documentation, and the technique IDs against MITRE ATT&CK v20.1, on 2026-11-08.

| What you did | ATT&CK technique | Where it should show up | If it is missing, check |
|---|---|---|---|
| Created a scheduled task (`LabTask`) | T1053.005 Scheduled Task | Security 4698; Security 4688 for schtasks.exe with its command line; Sysmon 1 (schtasks.exe) | Audit Other Object Access Events is on (4698). Audit Process Creation and "Include command line in process creation events" are on (4688) |
| Added a local user (`LabUser`) | T1136.001 Local Account | Security 4720; Sysmon 1 (net.exe) | That the command succeeded. 4720 is on by default on Windows client (User Account Management) |
| Created a service with an unusual path (`LabSvc`) | T1543.003 Windows Service | System 7045; Security 4697 only with extra auditing; Sysmon 1 (sc.exe) | 7045 is on by default. 4697 needs Audit Security System Extension, which the lab does not turn on |
| Ran an encoded PowerShell command (whoami) | T1059.001 PowerShell; T1027.010 Command Obfuscation | Security 4688 with the command line (the base64 string is visible); PowerShell 4104 with the decoded script block; Sysmon 1 (powershell.exe) | The command-line setting (4688) and Script Block Logging (4104). PowerShell 7 writes 4104 to PowerShellCore/Operational and has its own policy setting |

## In Hayabusa
- Run it as Chapter 2 shows, with no `-m`. The default level is informational, so every alert is kept. At `-m medium`, which Chapter 4's example uses, the two alerts below are hidden.
- The new service shows as **Svc Installed**, an informational-level rule on System 7045. Other Sigma rules may rate the same actions higher from the process-creation events (for example Suspicious Schtasks Schedule Types, high). The service's path under `C:\Users\Public\` also raises Uncommon Service Installation Image Path, a medium-level rule on the same 7045, so the service still shows at `-m medium`.
- The scheduled task shows as **Task Created**, an informational-level rule (Sec_4698_Info_TaskCreated).
- The new user shows as **Local User Account Created**, a low-level rule (Sec_4720_Info_AcctCreated_UsrAcctCreated).

- With `-p verbose`, the CSV also shows the ATT&CK tags. In the author's run on Windows 11 the four actions carried T1053.005 (the task), T1136.001 (the user), T1543.003 (the service) and T1059.001 (the encoded PowerShell); the whoami inside it adds Local Accounts Discovery (T1033, T1087.001). No rule tagged T1027.010: that mapping in the table above is the book's, because the command was base64-encoded.

## Things you will see that are not on the paper
The checks you ran before the clean snapshot are inside every export, so expect these, all older than the time on your paper:
- `LabTest`: a scheduled task created and deleted (4698 and its 4688).
- A 4104 for `Write-Output LabTest`.
- The Sysmon install (System 7045 for the Sysmon service and driver) and the audit policy changes from the build.

- The new user's 4720 carries the time you pressed Enter after typing the password, so it can come several seconds after the other planted events.
- More than one computer name: the names Windows setup gave the machine before you renamed it.

If your timeline mixes these up with the planted activity, check the times against your paper. That is the real lesson: in a real case nobody hands you the build history.

## Where the gaps usually come from
- No 7045 for LabSvc: run `./hayabusa log-metrics -d ~/case -U`. If System.evtx shows Sec instead of Sys, the System export is a second copy of Security. Export System again on the target with `/ow:true`, hash it and bring it across again. (This happened in the author's first test run.)
- Nothing from 4688 at all: Audit Process Creation is off.
- 4688 with no command line: the Administrative Templates setting is off.
- No 4104: Script Block Logging is off, or the test ran in a PowerShell window opened before the setting.
- No Sysmon events: the service isn't running (`Get-Service sysmon*`), or two Sysmon installs are fighting.
- Times that don't match your paper: Hayabusa ran without `-U`, or the paper used your watch instead of the target's clock.
