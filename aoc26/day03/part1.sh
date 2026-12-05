#!/bin/bash

FILE=$1

lines=()

while IFS= read line || [[ -n "$line" ]]; do
	lines+=("$line")
done < "$FILE"

square_count=0
for ((l=0; l<${#lines[@]}; l++)); do
	line="${lines[l]}"
#	echo "$line"
	for ((i=0; i<${#line}; i++)); do
		top_left="${line:i:1}"
#		echo "$top_left"
		if [[ "$top_left" == "#" ]]; then # found potential top left corner
#			echo "caught top_left"
			size=0
			subline="${line:i+1}"
#			echo "$subline"
			for ((j=0; j<${#subline}; j++)); do
				top_right="${subline:j:1}"
				((size++))
				if [[ "$top_right" == "#" ]]; then # found potential top right corner
#					echo "caught top_right"
					if ((size > 0)); then
						bottom_left="${lines[l+size]:i:1}"
						bottom_right="${lines[l+size]:i+size:1}"

						if [[ $bottom_left == "#" ]]; then
							if [[ $bottom_right == "#" ]]; then
								# found a square
								((square_count++))
							fi
						fi
					fi
				fi
			done
#			echo "$size"
		fi
	done
done

echo "$square_count"
