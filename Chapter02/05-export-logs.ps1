# Chapter 2, Your First Practice Loop: export the logs on the target and hash them.
# Status: TESTED by the author on 2026-12-15 (VMware Workstation Pro 25H2u1, Windows 11 Enterprise Evaluation 26H2,
#         build 26300.9457) and on 2026-12-13 (Windows 10 Home 22H2, build 19045.6466, with the reg add route).
#         The administrator-window check was added during the 2026-12-15 run; a run in a normal window stops with its message.
#         Mirrors the Chapter 2 final text (2026-11-08).
# If PowerShell says that running scripts is disabled on this system, run this first in the same window:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked.
# Run from an administrator PowerShell prompt on the Windows LAB target.
# The live log files are locked, so you export copies. In the lab, C:\Lab will do.
# In a real case, the exports go to your external evidence drive, never to the suspect host's own disk.

param([string]$Out = "C:\Lab")

# Helper, not in the book: this script needs an administrator window. In a normal window, commands fail with
# "A required privilege is not held by the client" or "Access is denied", and the Security log cannot be read.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This is not an administrator window. Close it, right-click Windows PowerShell, choose Run as administrator, and run the script again."
    exit 1
}

mkdir $Out -Force | Out-Null

# Helper, not in the book: wevtutil never overwrites an earlier export. The old files would stay,
# and you would hash them as if they were new. So stop before exporting anything.
$old = Get-ChildItem -Path $Out -Filter *.evtx -ErrorAction SilentlyContinue
if ($old) {
    Write-Error ("STOP: $Out already holds exports from an earlier run (" + ($old.Name -join ", ") + "). " +
        "Move them somewhere else, or export into a new folder: .\05-export-logs.ps1 -Out C:\Lab2")
    exit 1
}

wevtutil epl Security "$Out\Security.evtx"
wevtutil epl System "$Out\System.evtx"
wevtutil epl Microsoft-Windows-Sysmon/Operational "$Out\Sysmon.evtx"
wevtutil epl Microsoft-Windows-PowerShell/Operational "$Out\PowerShell.evtx"

# Helper, not in the book: never hash an incomplete set.
$failed = "Security", "System", "Sysmon", "PowerShell" | Where-Object { -not (Test-Path "$Out\$_.evtx") }
if ($failed) {
    Write-Error ("STOP: the export failed for " + ($failed -join ", ") + ". Read the wevtutil message above, fix it, " +
        "and run the script again into an empty folder.")
    exit 1
}

# SHA-256 by default, printed in capitals. Format-List keeps the full paths visible in a narrow console.
Get-FileHash "$Out\*.evtx" | Format-List
# Helper, not in the book: keep a copy of the hashes next to the exports, so they travel on the stick with them.
Get-FileHash "$Out\*.evtx" | Format-List | Out-File "$Out\hashes-windows.txt" -Encoding ascii
Write-Host "Now copy $Out onto a clean USB stick through your hypervisor's USB passthrough, eject it in Windows, and pull it out of the USB port while it is still connected to this machine."
