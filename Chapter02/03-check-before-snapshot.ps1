# Chapter 2, box "PROVE IT BEFORE YOU SNAPSHOT IT": prove the settings work before you take the clean snapshot.
# Status: TESTED by the author on 2026-12-15 (VMware Workstation Pro 25H2u1, Windows 11 Enterprise Evaluation 26H2,
#         build 26300.9457) and on 2026-12-13 (Windows 10 Home 22H2, build 19045.6466, with the reg add route).
#         The administrator-window check was added during the 2026-12-15 run; a run in a normal window stops with its message.
#         Mirrors the Chapter 2 final text (2026-11-08).
#         The gateway and leftover checks ran on 2026-12-15: both OK.
# If PowerShell says that running scripts is disabled on this system, run this first in the same window:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked.
# Run from an administrator PowerShell prompt on the Windows LAB machine, AFTER you have removed the NAT adapter,
# connected the guest-only network and set the static address.
# The test entries (LabTest, the 4104) stay in the logs, so you will see them again in your first practice loop.

# Helper, not in the book: this script needs an administrator window. In a normal window, commands fail with
# "A required privilege is not held by the client" or "Access is denied", and the Security log cannot be read.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This is not an administrator window. Close it, right-click Windows PowerShell, choose Run as administrator, and run the script again."
    exit 1
}

Write-Host "1. Audit policy: Process Creation and Other Object Access Events should show Success." -ForegroundColor Cyan
auditpol /get /category:*

Write-Host "2. Security log size: look for maxSize." -ForegroundColor Cyan
wevtutil gl Security

Write-Host "3. Sysmon: exactly one Sysmon service, not two." -ForegroundColor Cyan
Get-Service sysmon*

Write-Host "4. Scheduled task test: writes event ID 4698, and a 4688 that shows the full schtasks command line." -ForegroundColor Cyan
schtasks /create /tn LabTest /tr notepad.exe /sc once /st 23:59
schtasks /delete /tn LabTest /f

Write-Host "5. PowerShell test in a NEW PowerShell session (the logging policy is read once per session): writes event ID 4104." -ForegroundColor Cyan
powershell.exe -NoProfile -Command "Write-Output LabTest"

Write-Host "6. Network: only the static address on the guest-only network, no NAT adapter." -ForegroundColor Cyan
ipconfig

# Helpers, not in the book: find the test events and say plainly what is missing.
# Fields are read by name from the event XML, so this also works on Windows in other languages.
function Get-EventField($Event, $Name) {
    $field = ([xml]$Event.ToXml()).Event.EventData.Data | Where-Object { $_.Name -eq $Name }
    "$($field.'#text')".Trim()
}
function Show-Check($Ok, $Text, $Fix) {
    if ($Ok) { Write-Host "OK       $Text" -ForegroundColor Green }
    else     { Write-Host "MISSING  $Text. $Fix" -ForegroundColor Red; $script:missing++ }
}
$missing = 0
Write-Host ""
Write-Host "Looking up the test events..." -ForegroundColor Cyan

$e4698 = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4698 } -MaxEvents 20 -ErrorAction SilentlyContinue |
    Where-Object { (Get-EventField $_ 'TaskName') -eq '\LabTest' } | Select-Object -First 1
Show-Check ($null -ne $e4698) "4698: the LabTest task was logged" "Turn on Other Object Access Events (01-windows-logging.ps1)."

$e4688 = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4688 } -MaxEvents 200 -ErrorAction SilentlyContinue |
    Where-Object { (Get-EventField $_ 'NewProcessName') -like '*\schtasks.exe' } | Select-Object -First 1
Show-Check ($null -ne $e4688) "4688: the schtasks process was logged" "Turn on Process Creation (01-windows-logging.ps1)."
if ($e4688) {
    $cmdLine = Get-EventField $e4688 'CommandLine'
    Show-Check ($cmdLine -ne '') "4688 shows the command line: $cmdLine" "The 'Process Command Line' field is empty: enable 'Include command line in process creation events' in the Local Group Policy Editor (README.md, step 1; on Windows Home, the reg add line in README.md)."
}

# Match the script block text exactly. This script's own text also contains "LabTest" and may be logged too,
# so a plain text match could find the wrong event.
$e4104 = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-PowerShell/Operational'; Id = 4104 } -MaxEvents 50 -ErrorAction SilentlyContinue |
    Where-Object { (Get-EventField $_ 'ScriptBlockText') -eq 'Write-Output LabTest' } | Select-Object -First 1
Show-Check ($null -ne $e4104) "4104: the script block 'Write-Output LabTest' was logged" "Enable 'Turn on PowerShell Script Block Logging' in the Local Group Policy Editor (README.md, step 1; on Windows Home, the reg add line in README.md)."

$gateway = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway }
Show-Check ($null -eq $gateway) "no default gateway, so no route out" "This machine still has a gateway, probably through the NAT adapter. Isolate it first (guest-only network, static address, no gateway)."

# Leftovers from an earlier practice loop would end up in the clean snapshot, and 04 could not create them again.
$left = @()
if (Get-ScheduledTask -TaskName LabTask -ErrorAction SilentlyContinue) { $left += "LabTask (schtasks /delete /tn LabTask /f)" }
if (Get-LocalUser -Name LabUser -ErrorAction SilentlyContinue) { $left += "LabUser (net user LabUser /delete)" }
if (Get-Service -Name LabSvc -ErrorAction SilentlyContinue) { $left += "LabSvc (sc.exe delete LabSvc)" }
Show-Check ($left.Count -eq 0) "no LabTask, LabUser or LabSvc left from an earlier practice loop" ("Still here: " + ($left -join ", ") + ". Delete them with the commands in brackets")

Write-Host ""
if ($missing -eq 0) {
    Write-Host "All checks passed. You can take the clean snapshot." -ForegroundColor Green
} else {
    Write-Host "$missing check(s) missing. Fix them and run this script again in a NEW administrator window before you take the clean snapshot." -ForegroundColor Yellow
}
