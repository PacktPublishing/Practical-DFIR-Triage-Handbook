# Chapter 2: your practice lab

These files go with Chapter 2, *Getting Started: Language, Ground Rules, and Your Practice Lab*. They follow the chapter's order, and every command matches the final text (2026-11-09).

**Status:** tested by the author on 2026-12-13. Every script was run as a script, on VMware Workstation Pro 25H2u1 with a Windows 10 Home 22H2 target (build 19045.6466) and a Kali 2026.3 analysis machine, using Sysmon 15.22 and Hayabusa 4.3.1. The practice loop found all four planted actions, the new service (event 7045) included. Three checks were added after that run (leftovers in `03` and `04`, an existing `~/case` in `06`); they are syntax-checked but not yet run. `non-english-windows.md` is not tested: the author's Windows is in English. Chapter 2 suggests a Windows 11 evaluation for the target; this test used Windows 10 Home.

## Before you start
- Build the lab as Chapter 2 describes. You need two virtual machines on a guest-only network, with a NAT adapter only while you build them.
- Run the Windows scripts from an **administrator PowerShell** prompt on the Windows lab machine. The three `.sh` scripts run on the Linux analysis machine.
- Start the `.sh` scripts with bash, for example `bash 07-install-hayabusa-linux.sh`. A file downloaded from GitHub is not executable, so `./07-install-hayabusa-linux.sh` stops with "Permission denied" unless you run `chmod +x *.sh` first.
- To run a script, copy it into the lab on a clean USB stick, the same way the logs come out. Don't use a shared folder. After ejecting the stick in the guest, pull it out of the USB port while it is still connected to that machine, so the host never mounts it.
- Windows 11 blocks .ps1 scripts by default: the execution policy on Windows client is Restricted. Allow scripts for the current window only, then run them from their folder:
  ```powershell
  Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
  .\01-windows-logging.ps1
  ```
  PowerShell asks you to confirm: type Y and press Enter. The default answer is N, which leaves scripts blocked. This lasts only until you close the window, and doesn't change the machine's setting. You can also just type the commands from the book, or copy them out of the scripts one by one.
- **Windows Home** has no Local Group Policy Editor (`gpedit.msc`), so step 1 below cannot be done that way. Set the same two policies in the registry instead, from an administrator PowerShell:
  ```powershell
  reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f
  reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" /v EnableScriptBlockLogging /t REG_DWORD /d 1 /f
  ```
  The first puts the command line into event 4688, the second turns on Script Block Logging (event 4104). `03-check-before-snapshot.ps1` checks both.
- The scripts change audit policy and log sizes. Two of them create a user, a scheduled task and a service. **Lab machines only.**

## Order of use

| Step | File | Chapter 2 section | What it does |
|---|---|---|---|
| 1 | (by hand) | Building It | Two settings in the Local Group Policy Editor. Under Computer Configuration > Administrative Templates > System > Audit Process Creation, enable "Include command line in process creation events". Under Windows Components > Windows PowerShell, enable "Turn on PowerShell Script Block Logging" |
| 2 | `01-windows-logging.ps1` | Building It | Turns on the two audit subcategories and sets the Security and PowerShell log sizes to 1 GB |
| 3 | `02-install-sysmon.ps1` | Building It | Installs Sysmon from the Sysinternals download with your chosen configuration, then sets the Sysmon log size |
| 4 | `03-check-before-snapshot.ps1` | "Prove it before you snapshot it" box | Runs the checks from the box, then finds the test events for you |
| 5 | (by hand) | Building It | Take the clean snapshot |
| 6 | `04-planted-activity.ps1` | Building It, Your First Practice Loop | Creates the four planted actions. Run it after rolling back to the clean snapshot, and write down the UTC time from the target's own clock |
| 7 | `05-export-logs.ps1` | Your First Practice Loop | Exports the four logs to C:\Lab and hashes them |
| 3a | `07-install-hayabusa-linux.sh` | Building It | On the Linux machine, NAT adapter still on: checks the zip's SHA-256, unpacks Hayabusa into ~/tools/hayabusa, names it hayabusa, makes it executable and updates its rules |
| 8 | `06-usb-transfer-linux.sh` | Your First Practice Loop | On the Linux machine: mounts the stick read-only, copies the logs, hashes the copies and unmounts |
| 9 | `08-run-hayabusa.sh` | Your First Practice Loop | From ~/tools/hayabusa: `log-metrics -U` on ~/case (each file should show its own channel), then `dfir-timeline -w -U -s` with a CSV and an HTML report in ~/out, a new name per run. No `-m`: the default keeps informational alerts |
| 10 | `answer-key.md` | Table 2.1 | The full answer key. Read it only after you have written your notes |

**The author's lab:** VMware Workstation Pro on a Windows host, a Windows 10 x64 target and a Kali Linux analysis machine (Xfce desktop). For other hypervisors and desktops, see the last section.

## Other files
- `datasets.md`: the public datasets from "Where to Get Real Data", as links only.
- `non-english-windows.md`: what to do if your Windows is not in English.

## Other hypervisors and platforms
The book recommends the setup the author has tested. For other hypervisors, use your vendor's documentation for the equivalent setting, and keep the same rules: guest-only network, no shared folders or clipboard, a read-only transfer and hashes that match.
