#!/usr/bin/env bash
set -euo pipefail
source ./retry.sh
value="$(max_attempts)"
if [[ "$value" -lt 1 ]]; then
	echo "max_attempts must be positive" >&2
	exit 1
fi
echo "ok: max_attempts=$value"
