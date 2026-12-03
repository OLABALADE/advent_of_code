#!/bin/bash
set -euo pipefail
file="${1:-input.txt}"
input=$(< "$file")
waypoints="roygbv"

calc_step() {
  str=$1
  local steps=0 idx slice diff prev_idx=0
  for (( i=0; i<"${#str}"; i++)); do 
    ch="${str:i:1}"
    slice="${waypoints%$ch*}"
    idx="${#slice}"
    diff=$(( ($idx - $prev_idx + 6) % 6 ))
    (( steps+=(diff == 0 ? 6 : diff) ))
    prev_idx=$idx
  done
  echo "$steps"
}

sorted_input=""
waypoints2="oygbvr"
for ((i=5; i>=0; i--)) do
  ch="${waypoints2:i:1}"
  tmp="${input//[^$ch]/}"
  sorted_input+="$tmp"
done

part1=$(calc_step "$input")
part2=$(calc_step "$sorted_input")

echo "Part 1: $part1"
echo "Part 2: $part2"

