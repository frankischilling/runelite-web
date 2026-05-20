#!/usr/bin/env bash
set -euo pipefail

candidate="${1:-${RUNELITE_CREDENTIALS_FILE:-$HOME/.runelite/credentials.properties}}"

echo "Checking: $candidate"

if [[ ! -e "$candidate" ]]
then
	cat <<EOF
Missing credentials file.

Expected path:
  $candidate

Generate it by launching the official RuneLite launcher through the Jagex
Launcher after adding this to RuneLite's Client arguments:
  --insecure-write-credentials

If you run the Jagex Launcher through Wine, Flatpak, Bottles, or Lutris, the
file may be inside that environment's home directory instead of your host
~/.runelite directory.
EOF
	exit 1
fi

if [[ ! -f "$candidate" ]]
then
	echo "Path exists, but it is not a regular file." >&2
	exit 1
fi

if [[ ! -s "$candidate" ]]
then
	echo "File exists, but it is empty." >&2
	exit 1
fi

mode="$(stat -c '%a' "$candidate" 2>/dev/null || true)"
owner="$(stat -c '%U:%G' "$candidate" 2>/dev/null || true)"
lines="$(wc -l < "$candidate" | tr -d ' ')"

echo "Found credentials file."
echo "Owner: ${owner:-unknown}"
echo "Mode: ${mode:-unknown}"
echo "Lines: $lines"
echo
echo "Keys present:"
sed -n 's/^\([^#=[:space:]][^=]*\)=.*/  \1/p' "$candidate" | sort
echo

if grep -Eiq 'refresh|access|session|token|character|account' "$candidate"
then
	echo "Looks like a RuneLite/Jagex credentials file. Values were not printed."
else
	echo "Warning: no obvious token/session keys were detected. This may be the wrong file." >&2
	exit 1
fi
