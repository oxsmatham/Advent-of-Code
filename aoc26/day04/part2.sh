#!/bin/bash

FILE=$1

try() {
	local pattern_length=$1
	local i
	local idx
	local char
	local pattern=()

	for ((i=0; i<${#positions[@]}; i++)); do
		char="${instructions[i]}"
		if [[ $char == "?" ]]; then
			continue
		fi

		idx=$((positions[i] % pattern_length))

		if [[ -z "${pattern[$idx]:-}" ]]; then # pattern[idx] is unoccupied
			pattern[$idx]="$char"
		elif [[ "${pattern[$idx]}" != "$char" ]]; then # pattern[idx] is occupied and doesn't match
			return 1
		fi
	done

	return 0
}

big_instruction=""

while read instruction || [[ -n "$instruction" ]]; do
	big_instruction+="$instruction"
done < "$FILE"

positions=()
instructions=()
for ((i=0; i<${#big_instruction}; i++)); do
	char="${big_instruction:i:1}"
	if [[ "$char" != "?" ]]; then
		positions+=("$i")
		instructions+=("$char")
	fi
done

for ((pattern_length=1; pattern_length<=${#big_instruction}; pattern_length++)); do
	if try "$pattern_length"; then
		echo "$pattern_length"
		exit 0
	fi
done
