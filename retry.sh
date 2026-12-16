#!/usr/bin/env bash
max_attempts() {
	local value="${MAX_ATTEMPTS:-3}"
	if [[ ! "$value" =~ ^[1-9][0-9]*$ ]]; then
		echo "warning: invalid MAX_ATTEMPTS '$value', falling back to 3" >&2
		value=3
	fi
	echo "$value"
}

retry() {
	local max attempt=1
	max="$(max_attempts)"
	until "$@"; do
		if (( attempt >= max )); then
			return 1
		fi
		attempt=$((attempt + 1))
		echo "retry: attempt $attempt of $max" >&2
	done
}
