#!/usr/bin/env bash
# Runs each targeted test file; records actual exit status per file.
E=$(dirname "$0")
one(){ n=$(basename $1 .test.sh); s=$(date +%s); timeout 1500 bash $1 >$2/$n.log 2>&1; r=$?; echo "$n exit=$r secs=$(( $(date +%s)-s ))" >> $2/summary.txt; }
export -f one
: > $E/summary.txt
printf '%s\n' "$@" | xargs -P 5 -I{} bash -c "one tests/{}.test.sh $E"
echo ALLDONE >> $E/summary.txt
