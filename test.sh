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

calls=0
flaky() {
	calls=$((calls + 1))
	[[ "$calls" -ge 3 ]]
}
log="$(mktemp)"
MAX_ATTEMPTS=3 retry flaky 2>"$log"
if [[ "$calls" -ne 3 ]] || ! grep -qx "retry: attempt 2 of 3" "$log" || ! grep -qx "retry: attempt 3 of 3" "$log"; then
	echo "retry must log each retry as 'attempt N of M' and stop on success" >&2
	cat "$log" >&2
	exit 1
fi
echo "ok: retry logs attempt numbers until success"

always_fail() {
	false
}
if MAX_ATTEMPTS=3 retry always_fail 2>"$log"; then
	echo "retry must fail when every attempt fails" >&2
	exit 1
fi
if ! grep -qx "retry: attempt 3 of 3" "$log" || grep -q "attempt 4" "$log"; then
	echo "retry must log attempts up to max_attempts and no further" >&2
	cat "$log" >&2
	exit 1
fi
echo "ok: retry gives up after max_attempts"

if MAX_ATTEMPTS=1 retry always_fail 2>"$log"; then
	exit 1
fi
if [[ -s "$log" ]]; then
	echo "retry with MAX_ATTEMPTS=1 must not log a retry" >&2
	exit 1
fi
rm -f "$log"
echo "ok: retry with MAX_ATTEMPTS=1 does not retry"
echo "insights e2e: deliberate failure" >&2
exit 1
