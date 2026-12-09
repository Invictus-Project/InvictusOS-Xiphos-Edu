#!/usr/bin/env bash
# InvictusOS Xiphos Educational Software - uninstaller
# Removes every package that install.sh installed.
# Usage: sudo ./uninstall.sh        (asks for confirmation)
#        sudo ./uninstall.sh -y     (no questions)

set -euo pipefail

STATE_DIR="/var/lib/invictusos-xiphos"
STATE_FILE="$STATE_DIR/installed.list"

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

if [[ ! -s "$STATE_FILE" ]]; then
  echo "Nothing to uninstall (no packages recorded by install.sh)."
  exit 0
fi

mapfile -t PKGS < <(sort -u "$STATE_FILE")

# Only remove what is still installed
TO_REMOVE=()
for pkg in "${PKGS[@]}"; do
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    TO_REMOVE+=("$pkg")
  fi
done

if [[ ${#TO_REMOVE[@]} -eq 0 ]]; then
  echo "All recorded packages are already removed."
  rm -f "$STATE_FILE"
  exit 0
fi

echo "These packages will be removed:"
printf '  %s\n' "${TO_REMOVE[@]}"

if [[ "${1:-}" != "-y" ]]; then
  read -rp "Continue? [y/N] " ANSWER
  [[ "$ANSWER" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }
fi

apt-get purge -y "${TO_REMOVE[@]}"
apt-get autoremove -y --purge

rm -f "$STATE_FILE"
rmdir "$STATE_DIR" 2>/dev/null || true

echo "==> All InvictusOS Xiphos educational software removed."
