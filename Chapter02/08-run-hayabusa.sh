#!/usr/bin/env bash
# Chapter 2, Your First Practice Loop: run Hayabusa on the copies in ~/case.
# Status: TESTED by the author on 2026-12-15 and 2026-12-13 (Kali 2026.3, Hayabusa 4.3.1). Mirrors the Chapter 2 final text (2026-11-09).
#
# Usage: ./08-run-hayabusa.sh loop1        (give every run a new name: loop2, samples, ...)
#        ./08-run-hayabusa.sh samples ~/samples/hayabusa-sample-evtx-main   (second run, on the sample logs)
set -euo pipefail

RUN="${1:?Give this run a name, for example loop1}"
EVID="${2:-$HOME/case}"
OUT="$HOME/out"

cd ~/tools/hayabusa

# What each file holds: computer names, number of events, first and last timestamps (UTC), channel.
# Channels are shortened: Sec = Security, Sys = System, PwSh = PowerShell, Sysmon = Sysmon.
# If two files show the same channel and the same number of events, one export went wrong:
# export that log again on the target with /ow:true, hash it, and bring it across again.
./hayabusa log-metrics -d "$EVID" -U

mkdir -p "$OUT"
if [[ -e "$OUT/$RUN.csv" || -e "$OUT/$RUN.html" ]]; then
  echo "STOP: $OUT/$RUN.csv or $OUT/$RUN.html already exists. Give this run a new name."
  exit 1
fi

# No -m: the default keeps every level down to informational, which the lab's task (4698) and user (4720) need.
./hayabusa dfir-timeline -d "$EVID" -w -U -s -o "$OUT/$RUN.csv" -H "$OUT/$RUN.html"

echo "Timeline: $OUT/$RUN.csv   Report: $OUT/$RUN.html"
echo "Open the report with: firefox $OUT/$RUN.html &"
