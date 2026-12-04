#!/bin/bash

FILE=$1

numbers=()
number_counts=()

contains() {
	local x=$1
	shift
	local list=("$@")

	for i in "${list[@]}"; do
		if [[ "$i" == "$x" ]]; then
			return 0
		fi
	done
	return 1
}

get_index() {
	local idx=0
	local x=$1
	shift
	local list=("$@")

	for i in "${list[@]}"; do
		if [[ "$i" == "$x" ]]; then
			echo "$idx"
			return 0
		fi
		((idx++))
	done
	return 1
}

while read ID; do
	if ! contains "$ID" "${numbers[@]}"; then # numbers does not contain ID
		numbers=("${numbers[@]}" "$ID") # add ID to numbers
		number_counts=("${number_counts[@]}" 1) # add count of 1 to number_counts
	else # ID already exists in numbers
		index=$(get_index "$ID" "${numbers[@]}")
		((number_counts[index]++))
	fi
done < "$FILE"

combined=()

for i in "${!numbers[@]}"; do
	combined=("${combined[@]}" "${numbers[$i]};${number_counts[$i]}")
done

min1=0
min2=0
min3=0
count1=${#numbers[@]}
count2=${#numbers[@]}
count3=${#numbers[@]}

for i in "${combined[@]}"; do
	IFS=";" read -r ID count <<< "$i"
	
	if (( count <= count1 )); then
		count3=$count2
		min3=$min2
		count2=$count1
		min2=$min1
		count1=$count
		min1=$ID
	elif (( count <= count2 )); then
		count3=$count2
		min3=$min2
		count2=$count
		min2=$ID
	elif (( count <= count3 )); then
		count3=$count
		min3=$ID
	fi
done

result=$((min1 * min2 * min3))
echo "$result"
