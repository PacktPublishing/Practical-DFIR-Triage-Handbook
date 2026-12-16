# Chapter 2: your practice lab

These files go with Chapter 2, *Getting Started: Language, Ground Rules, and Your Practice Lab*. They follow the chapter's order, and every command matches the final text (2026-11-09).

**Status:** tested by the author on 2026-12-15. Every script was run as a script, on VMware Workstation Pro 25H2u1 with a Windows 11 Enterprise Evaluation target (version 26H2, build 26300.9457, Sysmon 15.31) and a Kali 2026.3 analysis machine with Hayabusa 4.3.1. The practice loop found all four planted actions. An earlier run on 2026-12-13 used a Windows 10 Home 22H2 target (build 19045.6466, Sysmon 15.22), with the `reg add` route below instead of the Local Group Policy Editor. `07-install-hayabusa-linux.sh` was run on 2026-12-13 only. `non-english-windows.md` is not tested: the author's Windows is in English.

**Versions:** the steps were tested with the versions above, and the expected results come from those runs. These tools change often, and a newer release can rename an option, change what a command prints, or add and rename detection rules. If something does not work as the book says, first follow the steps exactly as written, in this order, with the same versions where you can still get them, and read *If something looks wrong* below. Some downloads, such as Sysmon and the Windows 11 evaluation, always give you the latest version, so small differences there are expected. If a step still fails, report it through Packt's errata page for the book.

## What you need
The scripts use the same tools as the book, and they do not download them for you. Download these while each machine still has its NAT adapter, as Chapter 2 describes:
- **On the Windows machine:** Sysmon from Microsoft Sysinternals (the unzipped download, with `Sysmon64.exe`) and the `sysmonconfig.xml` file from Olaf Hartong's sysmon-modular, a release asset of that project. Put both in the same folder as the five `.ps1` files, for example `C:\LabTools`, and run the scripts from that folder. `auditpol`, `wevtutil`, `schtasks` and Windows PowerShell are part of Windows 11.
- **On the Kali machine:** the Hayabusa zip whose name ends in `-lin-x64-gnu.zip` (the book was tested with 4.3.1), in `~/Downloads`, with no other Hayabusa zip there. `07` installs it into `~/tools/hayabusa`, and `08` runs it from there. `07` also runs `update-rules`, which downloads the current rules, so run it before you remove the NAT adapter. For the last run of the practice loop, also download the Hayabusa sample logs.
- In the author's tests, Kali 2026.3 already had the other commands that the scripts use, such as `sha256sum`, `unzip`, `lsblk` and `udisksctl`. If `07` reports that `unzip` is not found, install it with `sudo apt install unzip` while you still have the NAT adapter.
- A clean USB stick, to bring the scripts in and take the logs out.

## Before you start
- Build the lab as Chapter 2 describes. You need two virtual machines on a guest-only network, with a NAT adapter only while you build them.
- Run the Windows scripts from an **administrator PowerShell** prompt on the Windows lab machine: right-click Windows PowerShell and choose **Run as administrator**. The title bar then starts with "Administrator:". Each script stops at once, with a message, if the window is not elevated. The three `.sh` scripts run on the Linux analysis machine.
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
| 11 | (by hand) | Your First Practice Loop | Clean up. Once the exports are safely on the Linux machine and you have checked the answer key, roll the target back to the clean snapshot (in VMware Workstation Pro: **VM** > **Snapshot** > **Revert to Snapshot**, or open the **Snapshot Manager**, select **clean** and click **Go To**). This removes everything `04` created, so the next loop starts clean. Without a snapshot, delete the three items by hand in an administrator PowerShell: `schtasks /delete /tn LabTask /f`, `net user LabUser /delete`, `sc.exe delete LabSvc`. On the Linux machine, move the copies aside before the next loop (for example `mv ~/case ~/case-loop1`), because `06` stops if `~/case` already holds exports |

## Why use the scripts
Type the commands from the book the first time, so that you see what each one does and how PowerShell or the shell on Kali responds. On later loops, the scripts save you time, and they check things that the commands alone do not. You can also use them from the start, once the tools in *What you need* are in place:
- All five `.ps1` stop at once if the PowerShell window is not elevated.
- `02` stops if your configuration file is not in the folder or Sysmon is already installed.
- `03` runs every check from the box, finds the test events, and reports OK or MISSING with the setting to fix. It also checks that there is no default gateway and that no LabTask, LabUser or LabSvc is left from an earlier loop.
- `04` runs only with `-IAmInTheLab`, stops if any of the three planted items already exists, and prints the start and end times in UTC from the target's own clock.
- `05` stops if `C:\Lab` already holds exports or if an export fails, and saves the hashes in `hashes-windows.txt`.
- `06` stops if `~/case` already holds exports or the stick is already mounted, checks that the mount is read-only, and shows the hashes recorded on the target next to the new ones.
- `07` shows the zip's SHA-256 and unpacks it only after you type `yes`.
- `08` stops if output with the same name already exists.

These scripts are for the lab only: they change settings, and `04` creates a user, a task and a service.

**The author's lab:** VMware Workstation Pro on a Windows host, a Windows 11 Enterprise Evaluation target (also tested on Windows 10 Home) and a Kali Linux analysis machine (Xfce desktop). For other hypervisors and desktops, see the last section.

## If something looks wrong
These come from the author's own test runs.
- `auditpol` says "A required privilege is not held by the client", or `03` reports the 4698 and 4688 as MISSING even though you set everything: the PowerShell window is not elevated. Open a new one with Run as administrator.
- `06` stops with "already mounted (probably writable)": something mounted the stick before you ran the script. A single click on the stick in the file manager is enough. Unmount it with `udisksctl unmount -b /dev/sdb1` (your partition), check with `lsblk` that its MOUNTPOINTS column is empty, and run `06` again. If unmount says the device is busy, `sudo fuser -vm /dev/sdb1` shows which program holds it, often a terminal opened inside the stick.
- `log-metrics` shows more than one computer name for the same files: Windows setup gives the machine temporary names (WIN-..., then DESKTOP-...) before you rename it, and the events from before the rename keep the old name. Check the first timestamps: they match your installation.
- The new user's 4720 is later than the other planted events: `net user LabUser *` waits while you type the password, and the account is created when you press Enter.
- To see MITRE ATT&CK tactics and techniques, run `dfir-timeline` with `-p verbose` and a new output name. The CSV then has MitreTactics and MitreTags columns. Hayabusa shortens the tactic names: Exec (Execution), Persis (Persistence), PrivEsc (Privilege Escalation), Disc (Discovery), LatMov (Lateral Movement), Stealth, DefImpair (Defense Impairment).

## Other files
- `datasets.md`: the public datasets from "Where to Get Real Data", as links only.
- `non-english-windows.md`: what to do if your Windows is not in English.

## Other hypervisors and platforms
The book recommends the setup the author has tested. For other hypervisors, use your vendor's documentation for the equivalent setting, and keep the same rules: guest-only network, no shared folders or clipboard, a read-only transfer and hashes that match.
