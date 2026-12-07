#!/bin/bash

FILE=$1

append() {
	local display=$1
	local value=$2

	if ((display == 0)); then
		echo "$value"
		return
	fi

	echo "${display}${value}"
}

multiply() {
	local display=$1 local A=$2

	echo "$((display * A))"
}

divide() {
	local display=$1
	local A=$2

	echo "$((display / A))"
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

	echo "$octal"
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


add_number() {
	local num=$1
	local element

	for element in "${numbers[@]}"; do
		if [[ "$num" == "$element" ]]; then
			return
		fi
	done

	numbers+=("$num")
}

display=0

read -a buttons < "$FILE"

numbers=()

for button1 in "${buttons[@]}"; do

	number1=$(use "$display" "$button1")

	add_number "$number1"

	for button2 in "${buttons[@]}"; do

		number2=$(use "$number1" "$button2")

		add_number "$number2"

		for button3 in "${buttons[@]}"; do

			number3=$(use "$number2" "$button3")
			
			add_number "$number3"
		done
	done
done

result=0
for ((i=0; i<${#numbers[@]}; i++)); do
	((result+=numbers[i]))
done

echo "${numbers[@]}"
echo "$result"
