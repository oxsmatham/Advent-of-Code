#!/bin/bash

FILE=$1

waypoints=("r" "o" "y" "g" "b" "v")

current="r"
curr_idx=0

read -r instructions < "$FILE"

r=0 o=0 y=0 g=0 b=0 v=0

for ((i=0; i<${#instructions}; i++)); do
	case "${instructions:i:1}" in
		r) ((r++)) ;;
		o) ((o++)) ;;
		y) ((y++)) ;;
		g) ((g++)) ;;
		b) ((b++)) ;;
		v) ((v++)) ;;
	esac
done

new_instructions=""

add_ins() {
	for ((i=0; i<$1; i++)); do
		new_instructions+="$2"
	done
}

add_ins $r "r"
add_ins $v "v"
add_ins $b "b"
add_ins $g "g"
add_ins $y "y"
add_ins $o "o"


total_steps=0


for ((i=0; i<${#new_instructions}; i++)); do
	ins="${new_instructions:i:1}"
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