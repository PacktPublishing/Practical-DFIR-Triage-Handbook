# Chapter 2, Building It: install Sysmon from the Sysinternals download with a public configuration.
# Status: TESTED by the author on 2026-12-15 (VMware Workstation Pro 25H2u1, Windows 11 Enterprise Evaluation 26H2,
#         build 26300.9457, Sysmon 15.31) and on 2026-12-13 (Windows 10 Home 22H2, build 19045.6466, Sysmon 15.22),
#         both with sysmon-modular's sysmonconfig.xml.
#         The administrator-window check was added during the 2026-12-15 run; a run in a normal window stops with its message.
#         Mirrors the Chapter 2 final text (2026-11-08).
# If PowerShell says that running scripts is disabled on this system, run this first in the same window:
#     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked.
# Run from an administrator PowerShell prompt, in the folder that holds Sysmon and your configuration file.
# Use ONE of: the Sysinternals download (this script) or the built-in Windows Sysmon feature. They cannot run together.
# Configurations named in the book: Olaf Hartong's sysmon-modular, SwiftOnSecurity's sysmon-config.

param(
    # Your configuration file's own name.
    [string]$Config = "sysmonconfig.xml"
)

# Helper, not in the book: this script needs an administrator window. In a normal window, commands fail with
# "A required privilege is not held by the client" or "Access is denied", and the Security log cannot be read.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This is not an administrator window. Close it, right-click Windows PowerShell, choose Run as administrator, and run the script again."
    exit 1
}

if (-not (Test-Path $Config)) {
    Write-Error ("Configuration file '$Config' not found in this folder. Put your configuration file here, " +
        "or give its name, for example: .\02-install-sysmon.ps1 -Config sysmonconfig-export.xml")
    exit 1
}

# PowerShell runs a program from the current folder only with .\ in front.
# x64 guest: Sysmon64.exe. Arm64 guest (Apple silicon Mac): Sysmon64a.exe from the same download.
if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { $exe = ".\Sysmon64a.exe" } else { $exe = ".\Sysmon64.exe" }

# Helper, not in the book: Sysmon installs only once. If it is already there, the install would fail.
$installed = Get-Service sysmon* -ErrorAction SilentlyContinue
if ($installed) {
    Write-Error ("Sysmon is already installed (service: " + ($installed.Name -join ", ") + "). " +
        "To change its configuration, run $exe -c $Config instead. To install it again, remove it first with $exe -u")
    exit 1
}

& $exe -accepteula -i $Config

# Now that the Sysmon log exists, raise its size to 1 GB as well.
wevtutil sl Microsoft-Windows-Sysmon/Operational /ms:1073741824
