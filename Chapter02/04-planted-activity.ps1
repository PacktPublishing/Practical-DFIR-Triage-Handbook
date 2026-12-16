# Chapter 2, Building It and Your First Practice Loop: produce activity worth finding.
# Status: TESTED by the author on 2026-12-15 (VMware Workstation Pro 25H2u1, Windows 11 Enterprise Evaluation 26H2,
#         build 26300.9457) and on 2026-12-13 (Windows 10 Home 22H2, build 19045.6466, with the reg add route).
#         The administrator-window check was added during the 2026-12-15 run; a run in a normal window stops with its message.
#         Mirrors the Chapter 2 final text (2026-11-08).
#         The leftover check at the top ran on 2026-12-15: nothing was left, so it did not stop.
# If PowerShell says that running scripts is disabled on this system, run this first in the same window:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked.
# Run from an administrator PowerShell prompt on the Windows LAB TARGET only, after rolling back to the clean snapshot.
# Before you start, write down the exact time in UTC from the target's own clock, and the machine's time zone.
# This creates a scheduled task, a local user and a service. Nothing downloads anything, and nothing harmful runs.

param([switch]$IAmInTheLab)
if (-not $IAmInTheLab) {
    Write-Error "This script creates a user, a task and a service. Run it only in the lab, with -IAmInTheLab."
    exit 1
}

# Helper, not in the book: this script needs an administrator window. In a normal window, commands fail with
# "A required privilege is not held by the client" or "Access is denied", and the Security log cannot be read.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This is not an administrator window. Close it, right-click Windows PowerShell, choose Run as administrator, and run the script again."
    exit 1
}

# Stop if an earlier run left the task, user or service behind: creating them again would fail, and log nothing new.
$left = @()
if (Get-ScheduledTask -TaskName LabTask -ErrorAction SilentlyContinue) { $left += "LabTask" }
if (Get-LocalUser -Name LabUser -ErrorAction SilentlyContinue) { $left += "LabUser" }
if (Get-Service -Name LabSvc -ErrorAction SilentlyContinue) { $left += "LabSvc" }
if ($left) {
    Write-Error ("STOP: still on this machine from an earlier run: " + ($left -join ", ") + ". Roll back to the clean snapshot. " +
        "If they are still there, the snapshot is not clean: delete them (schtasks /delete /tn LabTask /f, net user LabUser /delete, " +
        "sc.exe delete LabSvc), run 03-check-before-snapshot.ps1 and take the clean snapshot again.")
    exit 1
}

Write-Host ("Start (UTC, target clock): " + (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss") + "   Time zone: " + (Get-TimeZone).Id)

# 1. A scheduled task (ATT&CK T1053.005)
schtasks /create /tn LabTask /tr notepad.exe /sc once /st 23:59

# 2. A local user (T1136.001). net user asks for the password, so it never appears in a command line.
net user LabUser * /add

# 3. A service that points to an unusual path (T1543.003). The file does not exist: creating the service is
#    the part you want to see, and nothing runs. Type sc.exe in full, because in PowerShell sc means Set-Content.
sc.exe create LabSvc binpath= C:\Users\Public\labsvc.exe

# 4. A harmless command through PowerShell in base64 form, encoded by you (T1059.001, T1027.010).
#    Never run an encoded string that you have not decoded and read first.
$b = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes('whoami'))
powershell -EncodedCommand $b

Write-Host ("End (UTC, target clock): " + (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss"))
Write-Host "Write down what you did and these times, then turn the paper face down. Defender may react; if it does, write that down too."
