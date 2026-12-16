# Chapter 2, Building It: turn on the logging the rest of the book assumes.
# Status: TESTED by the author on 2026-12-15 (VMware Workstation Pro 25H2u1, Windows 11 Enterprise Evaluation 26H2,
#         build 26300.9457) and on 2026-12-13 (Windows 10 Home 22H2, build 19045.6466, with the reg add route).
#         The administrator-window check was added during the 2026-12-15 run; a run in a normal window stops with its message.
#         Mirrors the Chapter 2 final text (2026-11-08).
# If PowerShell says that running scripts is disabled on this system, run this first in the same window:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked.
# Run from an administrator PowerShell prompt on the Windows LAB machine only.
# Do the two Local Group Policy Editor steps by hand first (see README.md, step 1).
# Windows Home has no Local Group Policy Editor: use the two reg add lines in README.md instead.
# Non-English Windows: the subcategory names are translated; see non-english-windows.md.

# Helper, not in the book: this script needs an administrator window. In a normal window, commands fail with
# "A required privilege is not held by the client" or "Access is denied", and the Security log cannot be read.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This is not an administrator window. Close it, right-click Windows PowerShell, choose Run as administrator, and run the script again."
    exit 1
}

# Two audit subcategories, both off by default on Windows client:
# Process Creation (event ID 4688) and Other Object Access Events (event ID 4698).
auditpol /set /subcategory:"Process Creation" /success:enable
auditpol /set /subcategory:"Other Object Access Events" /success:enable

# Check the result: both lines should show "Success".
auditpol /get /category:*

# Raise the log sizes so events are not overwritten while you practise (1 GB each).
wevtutil sl Security /ms:1073741824
wevtutil sl Microsoft-Windows-PowerShell/Operational /ms:1073741824
# The Sysmon log does not exist until Sysmon is installed; 02-install-sysmon.ps1 sets its size.
