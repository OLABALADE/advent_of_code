#!/bin/bash
set -euo pipefail
#set -x
file=${1:-input.txt}

squares=0
count_squares() {
   local row1=${1:-0} row2=${2:-0} gap=${3:-0}
   local len=${#row1}
   local total=0
   local i

   for (( i = 0; i < len - gap; i++ )); do
        if [[ "${row1:i:1}" == "1" && "${row2:i:1}" == "1" && \
              "${row1:i+gap:1}" == "1" && "${row2:i+gap:1}" == "1" ]]; then
            (( total++ )) || true
        fi
    done

    squares=$total
}

grid=()
trees=()
r=0
has_tree=()

while IFS= read -r line; do
   line=${line%$'\r'}
   tmp="${line//#/1}"
   tmp="${tmp//./0}"
   grid+=("$tmp")
   for ((i=0; i<${#line}; i++)); do
     ch=${line:i:1}
     if [[ $ch == "#" ]]; then
       trees+=("$r:$i")
       has_tree+=(1)
     else
       has_tree+=(0)
     fi
   done
   ((++r)) 
done < "$file"

total_squares=0
rows=${#grid[@]}
cols=${#grid[0]}
for ((i=0; i <rows; i++)); do
  for ((j=i+1; j <rows; j++)); do
    gap=$((j - i))
    count_squares "${grid[i]}" "${grid[j]}" "$gap"
    ((total_squares += squares)) || true
  done
done

echo "Part 1 -> Total Squares: $total_squares"

total_squares2=0
for pos1 in "${trees[@]}"; do
  for pos2 in "${trees[@]}"; do
    if [[ $pos1 == $pos2 ]]; then
      continue
    fi
    r1=${pos1%:*}
    c1=${pos1#*:}

    r2=${pos2%:*}
    c2=${pos2#*:}

    ((dr = r2 - r1, dc = c2 - c1)) || true

    (( r3 = r1 - dc, c3 = c1 + dr, r4 = r2 - dc, c4 = c2 + dr )) || true

    if (( r3 >= 0 && r3 < rows && c3 >= 0 && c3 < cols && r4 >= 0 && r4 < rows && c4 >= 0 && c4 < cols )); then
      if (( has_tree[r3 * cols + c3] && has_tree[r4 * cols + c4] )); then
        ((++total_squares2))
      fi
    fi
  done
done

echo "Part 2 -> Total Squares: $((total_squares2 / 4))"
