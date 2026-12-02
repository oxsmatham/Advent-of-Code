#!/bin/bash

FILE=$1

waypoints=("r" "o" "y" "g" "b" "v")

current="r"
curr_idx=0

total_steps=0

read -r instructions < "$FILE"

for ((i=0; i<${#instructions}; i++)); do
	ins="${instructions:i:1}"
#	echo "$ins"
	steps=0

	if [[ "$current" == "$ins" ]]; then
		((total_steps += 6))
	else
		while [[ "$current" != "$ins" ]]; do
			((steps++))
			((curr_idx++))

			if ((curr_idx >= ${#waypoints[@]})); then
				curr_idx=0
			fi
			current="${waypoints[curr_idx]}"
		done
	fi
	((total_steps += steps))
done

echo "$total_steps"
