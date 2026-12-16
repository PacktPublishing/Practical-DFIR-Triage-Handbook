# Practical DFIR Triage Handbook

This is the companion repository for *Practical DFIR Triage Handbook* by Marino Bekios, published by Packt. It holds the commands, scripts, templates and answer keys that go with the book. There is one folder per chapter, added as each chapter is published.

| Folder | Chapter | What is in it |
|---|---|---|
| `Chapter02/` | Chapter 2, *Getting Started: Language, Ground Rules, and Your Practice Lab* | Logging setup for the Windows lab machine, the Sysmon install, a check before the clean snapshot, the planted activity, log export and hashing, the USB transfer to the Linux machine, running Hayabusa, the answer key, dataset links, and notes for non-English Windows |
| `Chapter03/` | Chapter 3, *The Triage Mindset & Decision Framework* | A blank living incident document ("Spreadsheet of Doom"), with one synthetic example row per sheet |

## Before you run anything

- **Lab only.** This applies to every chapter folder. Many of the scripts change system settings, and some create users, scheduled tasks or services so that you have activity to find. Each folder's README says what its scripts change. Run them only in the book's lab: the machines you build in Chapter 2, and any machine a later chapter adds to it. Never run them on a production system or on your everyday computer.
- **No real data, no live malware.** Everything here is synthetic. Public datasets are linked, not copied, because their licences differ.
- **Read the chapter first.** Each folder follows its chapter, in the chapter's order. The book explains why each step is there.

## Status of each file

Every file says at the top whether the author has run it in his own lab:
- **Not yet tested:** it matches the book and has been syntax-checked, but has not yet been run as a whole in the lab.
- **Tested (date, platform):** the author ran it on that date, on that platform.

The book recommends the setup the author has tested: VMware Workstation Pro on a Windows host, a Windows lab machine and a Linux analysis machine. For other hypervisors, see your vendor's documentation for the equivalent setting.

Each chapter folder's README lists the versions the author tested with. These tools change often, and a newer version can rename an option, change what a command prints, or add detection rules. If something does not work as the book says, first follow the steps exactly as written, in the book's order, with the same versions where you can still get them, and read that folder's README. If it still fails, report it through Packt's errata page (see below).

## Licence

The files in this repository are released under the MIT License. See `LICENSE`.

## Errata and feedback

If something in a script or a command does not work as the book says, please report it through Packt's errata page for the book.
