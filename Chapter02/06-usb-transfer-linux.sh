#!/usr/bin/env bash
# Chapter 2, Your First Practice Loop: bring the exports into the Linux analysis machine, read-only.
# Status: TESTED by the author on 2026-12-15 and 2026-12-13 (Kali 2026.3 on VMware Workstation Pro 25H2u1).
#         Mirrors the Chapter 2 final text (2026-11-08).
#         On 2026-12-15 the already-mounted check stopped a read-write mount, as designed, and the ~/case check ran on an empty ~/case.
# Method (the author's): clean USB stick, hypervisor USB passthrough, read-only mount, copy to the working disk,
# check the SHA-256 values against the ones from the target, unmount, pull the stick out, work only on the copies.
#
# BEFORE you attach the stick, make sure automatic mounting is off, as your desktop user, not root.
# Kali's default Xfce desktop (off by default; these lines keep it off):
#     xfconf-query -c thunar-volman -p /automount-drives/enabled -n -t bool -s false
#     xfconf-query -c thunar-volman -p /automount-media/enabled -n -t bool -s false
# Ubuntu's GNOME desktop:
#     gsettings set org.gnome.desktop.media-handling automount false
# Read-only has to come before any writable mount. Do not click the stick's icon on the desktop or in the file manager.
# In a real case, a hardware write blocker is what guarantees that nothing writes to the stick itself.
#
# Usage: find the stick's partition with lsblk. Its MOUNTPOINTS column must be empty; if it is not, unmount it first,
# for example: udisksctl unmount -b /dev/sdb1. A single click on the stick in the file manager mounts it read-write. Then run:
#     ./06-usb-transfer-linux.sh /dev/sdb1
set -euo pipefail

DEV="${1:-}"
if [[ -z "$DEV" ]]; then
  echo "Usage: $0 <partition, for example /dev/sdb1>. Run lsblk first and check which device the stick is."
  lsblk
  exit 1
fi

MNT=/mnt/usb
CASE="$HOME/case"

if compgen -G "$CASE/*.evtx" >/dev/null; then
  echo "STOP: $CASE already holds .evtx files from an earlier run. Move them aside first, for example: mv ~/case ~/case-old"
  ls -l "$CASE"/*.evtx
  exit 1
fi

if findmnt -rn -S "$DEV" >/dev/null; then
  echo "STOP: $DEV is already mounted (probably writable). Unmount it and fix the automount setting first."
  findmnt -S "$DEV"
  exit 1
fi

sudo mkdir -p "$MNT"
sudo mount -o ro "$DEV" "$MNT"

# Make sure the mount really is read-only before copying anything.
if ! findmnt -rno OPTIONS "$MNT" | tr ',' '\n' | grep -qx ro; then
  echo "STOP: $MNT is not mounted read-only. Unmounting."
  sudo umount "$MNT"
  exit 1
fi

mkdir -p "$CASE"
cp "$MNT"/Lab/*.evtx "$CASE"/
[[ -f "$MNT/Lab/hashes-windows.txt" ]] && cp "$MNT/Lab/hashes-windows.txt" "$CASE"/

echo "SHA-256 of the copies (lower case). They must match the target's values (Windows prints them in capitals):"
sha256sum "$CASE"/*.evtx
[[ -f "$CASE/hashes-windows.txt" ]] && { echo; echo "Values recorded on the target:"; cat "$CASE/hashes-windows.txt"; }

sudo umount "$MNT"
echo "Unmounted. Pull the stick out while it is still connected to this machine. From here on you work only on the copies in $CASE."
