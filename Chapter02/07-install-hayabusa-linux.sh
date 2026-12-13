#!/usr/bin/env bash
# Chapter 2, Building It: install Hayabusa on the Linux analysis machine, while it still has its NAT adapter.
# Status: TESTED by the author on 2026-12-13 (Kali 2026.3, Hayabusa 4.3.1). Mirrors the Chapter 2 final text (2026-11-09).
#
# First download the zip whose name ends in -lin-x64-gnu.zip from
#     https://github.com/Yamato-Security/hayabusa/releases
# into ~/Downloads, and keep only one Hayabusa zip there.
# Compare the hash this script prints with the one shown next to the file on the Releases page (the part after sha256:).
set -euo pipefail

sha256sum ~/Downloads/hayabusa-*-lin-x64-gnu.zip
read -r -p "Does the hash match the one on the Releases page? Type yes to go on: " ok
[[ "$ok" == "yes" ]] || { echo "Stopped. Download the zip again."; exit 1; }

# unzip -d creates only the last folder, so make the whole path first.
mkdir -p ~/tools/hayabusa
unzip ~/Downloads/hayabusa-*-lin-x64-gnu.zip -d ~/tools/hayabusa
cd ~/tools/hayabusa
# The zip has no folder inside it, and the program arrives without execute permission.
mv hayabusa-*-lin-x64-gnu hayabusa
chmod +x hayabusa
# Needs the internet, so it belongs to the build.
./hayabusa update-rules

echo "Done. Always run Hayabusa from ~/tools/hayabusa: it writes its error logs to ./logs there."
echo "Keep your evidence somewhere else (the book uses ~/case)."
echo "While you still have the connection, also download the Hayabusa sample logs (hayabusa-sample-evtx) and leave the zip as it is."
