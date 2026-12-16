#!/usr/bin/env bash
set -euo pipefail
source ./retry.sh
value="$(max_attempts)"
if [[ "$value" -lt 1 ]]; then
	echo "max_attempts must be positive" >&2
	exit 1
fi
echo "ok: max_attempts=$value"
for bad in abc 0 -2 1.5 "3x"; do
	out="$(MAX_ATTEMPTS="$bad" max_attempts 2>/dev/null)"
	err="$(MAX_ATTEMPTS="$bad" max_attempts 2>&1 >/dev/null)"
	if [[ "$out" != "3" || -z "$err" ]]; then
		echo "invalid MAX_ATTEMPTS '$bad' must warn on stderr and fall back to 3" >&2
		exit 1
	fi
done
echo "ok: invalid MAX_ATTEMPTS falls back to 3"
echo "insights e2e: deliberate failure" >&2
exit 1
