#!/usr/bin/env bash
max_attempts() {
	local value="${MAX_ATTEMPTS:-3}"
	if [[ ! "$value" =~ ^[1-9][0-9]*$ ]]; then
		echo "warning: invalid MAX_ATTEMPTS '$value', falling back to 3" >&2
		value=3
	fi
	echo "$value"
}
