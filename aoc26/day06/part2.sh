#!/opt/homebrew/bin/bash

# --- Part One ---

FILE=$1

declare -A neighbours

while read -r line; do
	IFS="-" read light neighbour <<< "$line"
	IFS="," read -a neighbour_array <<< "$neighbour"
	for n in "${neighbour_array[@]}"; do
		neighbours["$light"]+="$n,"
		neighbours["$n"]+="$light,"
	done
done < "$FILE"

#declare -p neighbours

declare -a corners
declare -a edges
declare -a middles

for neighbour in "${!neighbours[@]}"; do
#	echo "$neighbour"
	IFS="," read -a array <<< "${neighbours[$neighbour]}"
	case "${#array[@]}" in
		2)
			corners+=("$neighbour")
			;;
		3)
			edges+=("$neighbour")
			;;
		4)
			middles+=("$neighbour")
			;;
		*)
			echo "something went wrong!"
			echo "$neighbour" "${neighbours[$neighbour]}"
			echo "${array[@]}" "${#array}"
			;;
	esac
done

#declare -p corners
#declare -p edges
#declare -p middles

corner="${corners[0]}"

declare -a grid=("$corner,")

get_at() {
	local row=$1
	local col=$2

	IFS="," read -a array <<< "${grid[$row]}"
	echo "${array[$col]}"
}

last="$(get_at 0 0)"

row="${grid[0]}"

declare -a visited=("$corner")

is_in() {
	local array=$1
	local element=$2

	IFS="," read -a split_array <<< "$array"

	for e in "${split_array[@]}"; do
		if [[ "$e" == "$element" ]]; then
			return 0
		fi
	done
	return 1
}

is_in_array() {
	local -n array=$1
	local element=$2

	for e in "${array[@]}"; do
		if [[ "$e" == "$element" ]]; then
			return 0
		fi
	done
	return 1
}

n="${#edges[@]}"
n=$((n / 4 + 2))

#declare -p corners

for ((i=0; i<n-2; i++)); do
	for edge in "${edges[@]}"; do
		if is_in "${neighbours[$last]}" "$edge" && ! is_in_array visited "$edge"; then
			visited+=("$edge")
			grid[0]+="$edge,"
			last="$edge"
			break
		fi
	done
done

for corner in "${corners[@]}"; do
	if is_in "${neighbours[$last]}" "$corner" && ! is_in_array visited "$corner"; then
		grid[0]+="$corner"
		visited+=("$corner")
		break
	fi
done


# corner has two parts
# first path is grid[0]
# find second path:

last="$(get_at 0 0)"

for ((i=1; i<n-1; i++)); do
	for edge in "${edges[@]}"; do
		if is_in "${neighbours[$last]}" "$edge" && ! is_in_array visited "$edge"; then
			grid[$i]+="$edge,"
			last="$edge"
			visited+=("$edge")
			break
		fi
	done
done

for corner in "${corners[@]}"; do
	if is_in "${neighbours[$last]}" "$corner" && ! is_in_array visited "$corner"; then
		grid[$i]+="$corner,"
		visited+=("$corner")
		break
	fi
done


# fill grid

for ((row=1; row<n; row++)); do
	for ((col=1; col<n; col++)); do
		above=$(get_at $((row-1)) $col)
		left=$(get_at $row $((col-1)))

		if (( row < n-1 && col < n-1 )); then
			# search middles
			for middle in "${middles[@]}"; do
				if is_in "${neighbours[$left]}" "$middle" && is_in "${neighbours[$above]}" "$middle" && ! is_in_array visited "$middle"; then
					grid[$row]+="$middle,"
					visited+=("$middle")
					break
				fi
			done
		elif (( col == n-1 && row < n-1 )); then
			# search edges
			for edge in "${edges[@]}"; do
				if is_in "${neighbours[$left]}" "$edge" && is_in "${neighbours[$above]}" "$edge" && ! is_in_array visited "$edge"; then
					grid[$row]+="$edge,"
					visited+=("$edge")
					break
				fi
			done
		elif (( row == n-1)); then
			if (( col == n-1 )); then
				# search corners
				for corner in "${corners[@]}"; do
					if is_in "${neighbours[$left]}" "$corner" && is_in "${neighbours[$above]}" "$corner" && ! is_in_array visited "$corner"; then
						grid[$row]+="$corner,"
						visited+=("$corner")
						break
					fi
				done
			else
				# search edges
				for edge in "${edges[@]}"; do
					if is_in "${neighbours[$left]}" "$edge" && is_in "${neighbours[$above]}" "$edge" && ! is_in_array visited "$edge"; then
						grid[$row]+="$edge,"
						visited+=("$edge")
						break
					fi
				done
			fi
		fi
	done
done

#echo "$(get_at "$((n/2))" "$((n/2))")"

# --- Part Two ---

declare -A rows cols

for ((i=0; i<n; i++)); do
	for ((j=0; j<n; j++)); do
		light="$(get_at $i $j)"

		if [[ "$light" == "1" ]]; then
#			echo "found 1"
#			echo "i: $i j: $j"
			cols[1]="$j"
			rows[1]="$i"
		elif [[ "$light" == "2" ]]; then
#			echo "found 2"
#			echo "i: $i j: $j"
			cols[2]="$j"
			rows[2]="$i"
		elif [[ "$light" == "3" ]]; then
#			echo "found 3"
#			echo "i: $i j: $j"
			cols[3]="$j"
			rows[3]="$i"
		elif [[ "$light" == "2026" ]]; then
#			echo "found 2026"
#			echo "i: $i j: $j"
			cols[2026]="$j"
			rows[2026]="$i"
		fi
	done
done

declare -A x_coords y_coords

x_coords=([1]=47 [2]=29 [3]=56)
y_coords=([1]=30 [2]=59 [3]=35)

delta_row=$((rows[2] - rows[1]))
delta_col=$((cols[2] - cols[1]))

delta_x=$((x_coords[2] - x_coords[1]))
delta_y=$((y_coords[2] - y_coords[1]))

if ((delta_x == delta_col)); then
	x_axis="col"
	x_sign=1
elif ((delta_x == -delta_col)); then
	x_axis="col"
	x_sign=-1
elif ((delta_x == delta_row)); then
	x_axis="row"
	x_sign=1
elif ((delta_x == -delta_row)); then
	x_axis="row"
	x_sign=-1
fi

if ((delta_y == delta_col)); then
    y_axis="col"
    y_sign=1
elif ((delta_y == -delta_col)); then
    y_axis="col"
    y_sign=-1
elif ((delta_y == delta_row)); then
    y_axis="row"
    y_sign=1
elif ((delta_y == -delta_row)); then
    y_axis="row"
    y_sign=-1
fi

delta_row=$((rows[2026] - rows[1]))
delta_col=$((cols[2026] - cols[1]))

if [[ "$x_axis" == "col" ]]; then
    x=$((x_coords[1] + x_sign * delta_col))
else
    x=$((x_coords[1] + x_sign * delta_row))
fi

if [[ "$y_axis" == "col" ]]; then
    y=$((y_coords[1] + y_sign * delta_col))
else
    y=$((y_coords[1] + y_sign * delta_row))
fi

echo "($x,$y)"
