#!/opt/homebrew/bin/bash

FILE=$1

declare -A coords
declare -a to_be_handled

handle_it() {
	local -n parts=$1

	case "${#parts[@]}" in
		4) # A is at 10606,13707
			coords[${parts[0]}]="${parts[3]}"
			return 0
			;;
		5) # B is +17,-161 from A
			if [[ -v 'coords[${parts[4]}]' ]]; then
				IFS="," read -a c <<< "${coords[${parts[4]}]}"
				Ax="${c[0]}"
				Ay="${c[1]}"

				IFS="," read -a c <<< "${parts[2]}"
				Bx="${c[0]}"
				By="${c[1]}"
				
				x=$((Ax + Bx))
				y=$((Ay + By))
				coords[${parts[0]}]="$x,$y"

				return 0
			else
				return 1
			fi
			;;
		6) # SHOVEL is between F and C
			if [[ -v 'coords[${parts[3]}]' ]] && [[ -v 'coords[${parts[5]}]' ]]; then
				IFS="," read -a c <<< "${coords[${parts[3]}]}"
				Fx="${c[0]}"
				Fy="${c[1]}"

				IFS="," read -a c <<< "${coords[${parts[5]}]}"
				Cx="${c[0]}"
				Cy="${c[1]}"

				x=$(((Fx + Cx) / 2))
				y=$(((Fy + Cy) / 2))

				coords[${parts[0]}]="$x,$y"

				return 0
			else
				return 1
			fi
			;;
		*)
			echo "some rlly bad"
			echo "${parts[@]}"
			return 1
			;;
	esac
}
	
while IFS=" " read -a line; do
	if ! handle_it line; then
		to_be_handled+=("${line[*]}")
	fi
done < "$FILE"

# declare -p to_be_handled
# declare -p coords

for handle in "${to_be_handled[@]}"; do
	echo "$handle"
done

while [[ "${#to_be_handled[@]}" != 0 ]]; do
	count=${#to_be_handled[@]}
	for i in "${!to_be_handled[@]}"; do
		IFS=" " read -a line <<< "${to_be_handled[$i]}"

		if handle_it line; then
			unset 'to_be_handled[i]'
		fi
	done
	if (( count == ${#to_be_handled[@]} )); then
		echo "done"
		break
	fi
done

echo "${coords['SHOVEL']}"
