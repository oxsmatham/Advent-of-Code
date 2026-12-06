#!/bin/bash

FILE=$1

number_instructions=0 

try() {
	local pattern_length=$1
	local i
	local idx
	local char
	local pattern=()

	for ((i=0; i<${#instruction}; i++)); do
		char="${instruction:i:1}"
		if [[ $char == "?" ]]; then
			continue
		fi

		idx=$((i % pattern_length))

		if [[ -z "${pattern[$idx]:-}" ]]; then # pattern[idx] is unoccupied
			pattern[$idx]="$char"
		elif [[ "${pattern[$idx]}" != "$char" ]]; then # pattern[idx] is occupied and doesn't match
			return 1
		fi
	done

	return 0
}

while read instruction || [[ -n "$instruction" ]]; do

	for ((pattern_length=1; pattern_length<=${#instruction}; pattern_length++)); do
		if try "$pattern_length"; then
			((number_instructions+=pattern_length))
			continue 2
		fi
	done
done < "$FILE"


echo "$number_instructions"
