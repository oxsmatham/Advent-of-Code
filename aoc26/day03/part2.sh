#!/bin/bash

FILE=$1

lines=()

while IFS= read line || [[ -n "$line" ]]; do
	lines+=("$line")
done < "$FILE"

square_count=0
height="${#lines[@]}"


for ((row=0; row<height; row++)); do
	line="${lines[row]}"

	for ((col=0; col<${#line}; col++)); do
		top_left="${line:col:1}"

		if [[ "$top_left" != "#" ]]; then
			continue
		fi

		for ((down=row+1; down<height; down++)); do
			d=$((down - row))
			subline="${lines[down]:col}"

			for ((r=1; r<${#subline}; r++)); do
				top_right="${subline:r:1}"

				if [[ "$top_right" != "#" ]]; then
					continue
				fi

				bottom_left_row=$((row + r))
				bottom_left_col=$((col - d))

				bottom_right_row=$((row + d + r))
				bottom_right_col=$((col + r - d))

                if (( bottom_left_col < 0 ||
                      bottom_right_col < 0 ||
                      bottom_left_row >= height ||
                      bottom_right_row >= height )); then
                    continue
                fi

                if (( bottom_left_col >= ${#lines[bottom_left_row]} || bottom_right_col >= ${#lines[bottom_right_row]} )); then
                    continue
                fi

				bottom_left="${lines[bottom_left_row]:bottom_left_col:1}"
				bottom_right="${lines[bottom_right_row]:bottom_right_col:1}"

				if [[ "$bottom_left" == "#" && "$bottom_right" == "#" ]]; then
					((square_count++))
				fi
			done
		done
	done
done


part1_count=$(bash part1.sh "$FILE")

((square_count+=part1_count))

echo "$square_count"
