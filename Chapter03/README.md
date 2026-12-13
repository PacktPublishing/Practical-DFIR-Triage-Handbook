# Chapter 3: the living incident document

This file goes with Chapter 3, *The Triage Mindset & Decision Framework*. The chapter tells you to keep a living incident document from the first minute, often called a "Spreadsheet of Doom" or SOD. This is a blank one to start from.

**Status:** template, nothing to run. Matches the final text of Chapter 3 (2026-11-25). Checked by the author on 2026-12-13: it opens in Microsoft Excel with all eight sheets and their example rows.

## incident-notes-template.xlsx

One sheet for each section the chapter lists, plus a findings log and a gaps list:

| Sheet | What goes in it |
|---|---|
| Summary | Incident ID, when it opened (UTC), the trigger, the incident lead, the current scope, the open investigative questions (IQs), the status |
| Tasks | Who is doing what, for which IQ, and whether it is done |
| Systems | Every host you suspect, have confirmed, or have cleared, with how you know |
| Accounts | The same for accounts |
| IOCs | Each indicator, where it came from, how confident you are, and where you checked it ("looked up only", "not uploaded") |
| Timeline | One row per event, in UTC, with the source artifact |
| Findings log | One row per observation: the IQ, what you observed, what it supports, your confidence, the alternatives you tested, the gaps, what you decided and the next IQ, the command and tool version, the hash, the time in UTC. One row can carry the one-line decision record from Chapter 3 |
| Gaps | What you cannot see yet, why it matters, and who can close it |

Master findings do not go in this file. Chapter 3 keeps them in a separate master findings document, as TrustedSec and Chapter 5 do.

The findings log carries the habit from Chapter 2 into your notes: say what you observed, what it supports, and what else could explain it.

Each sheet has one example row, marked EXAMPLE, taken from the chapter's walkthrough (the encoded PowerShell alert on CORP-FIN-033). Delete those rows before you use the file. Everything in them is invented: the IP addresses come from the documentation ranges (RFC 5737), the domain uses the reserved `.example` name (RFC 2606), and the hashes are placeholders.

Keep all times in UTC. On a real case, keep the file where your team keeps case material, not on the host you are examining.
