#!/bin/bash

FILE=$1

append() {
	local display=$1
	local value=$2
	local new

	if ((display == 0)); then
		echo "$value"
		return
	fi

	new="${display}${value}"
	
	check_length "$display" "$new"
}

multiply() {
	local display=$1 
	local A=$2

	check_length "$display" "$((display * A))"
}

divide() {
	local display=$1
	local A=$2

	check_length "$display" "$((display / A))"
}

replace() {
	local display=$1
	local A=$2
	local B=$3

	echo "${display//$A/$B}"
}

oct() {
	local display=$1
	local octal=$(printf "%o" "$display")

	check_length "$display" "$octal"
}

bksp() {
	local display=$1

	if (( "${#display}" == 1 )); then
		echo 0
	else
		echo "${display%?}"
	fi
}



use() {
	local display=$1
	local button="${2//[\[\]]/}"
	local value="${button//[^0-9]/}"
	local A
	local B

	case "$button" in
		[0-9])
			append "$display" "$value"
			;;
		*"*"*)
			multiply "$display" "$value"
			;;
		*"/"*)
			divide "$display" "$value"
			;;
		*"->"*)
			A="${button%%->*}"
			B="${button#*->}"
			replace "$display" "$A" "$B"
			;;
		"oct")
			oct "$display"
			;;
		"bksp")
			bksp "$display"
			;;
		*)
			echo "$button"
			exit 1
	esac
}

check_length() {
	local old=$1
	local new=$2

	if (( "${#new}" > 4 )); then
		echo "$old"
	else
		echo "$new"
	fi
}

is_dupe() {
	local num=$1

	if [[ "${visited[$num]}" == "1" ]]; then
		return 0
	fi
	return 1
}


read -a buttons < "$FILE"

numbers=(0)
queue=(0)
visited=()
visited[0]=1

while (( "${#queue[@]}" > 0 )); do
	idx=$((${#queue[@]} - 1))
	display="${queue[$idx]}"
	unset "queue[$idx]"
	for button in "${buttons[@]}"; do
		num=$(use "$display" "$button")
		if (( "${#num}" > 4 )); then
			continue
		fi
		if is_dupe "$num"; then
			continue
		fi
		queue+=("$num")
		numbers+=("$num")
		visited["$num"]=1
	done
done


result=0
for number in "${numbers[@]}"; do
	((result+=number))
done

# echo "${numbers[@]}"
echo "$result"
