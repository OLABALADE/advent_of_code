#!/bin/bash
set -euo pipefail
file="${1:-input.txt}"

part1=$(sort "$file" | uniq -c | sort -nr | tr -s ' ' | cut -d ' ' -f3 | head -n3 | paste -sd'*' | bc)
part2=$(sort "$file" | uniq -c | sort -n  | tr -s ' ' | cut -d ' ' -f3 | head -n3 | paste -sd'*' | bc)

printf 'Part 1: %s\n' "$part1"
printf 'Part 2: %s\n' "$part2"
