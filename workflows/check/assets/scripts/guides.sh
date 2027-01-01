#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
# The router format is intentionally limited to three lines per task.
task_pattern='^  - task: ([a-z][a-z0-9-]*)$'
story_pattern='^    stories: \[(PT-[0-9]+(, PT-[0-9]+)*)\]$'
path_pattern='^    read: \[([A-Za-z0-9_./-]+(, [A-Za-z0-9_./-]+)*)\]$'
tasks=" "
stories=" "
count=0
exec <docs/agents/index.yaml
IFS= read -r schema
IFS= read -r routes
[[ $schema == "schema: 1" && $routes == routes: ]]
while IFS= read -r line; do
    [[ $line =~ $task_pattern ]]
    task=${BASH_REMATCH[1]}
    [[ $tasks != *" $task "* ]]
    tasks+="$task "
    IFS= read -r line
    [[ $line =~ $story_pattern ]]
    for story in ${BASH_REMATCH[1]//,/}; do
        [[ $story =~ ^PT-0(0[1-9]|1[0-9]|2[0-9]|3[0-4])$ && $stories != *" $story "* ]]
        stories+="$story "
        count=$((count + 1))
    done
    IFS= read -r line
    [[ $line =~ $path_pattern ]]
    for file in ${BASH_REMATCH[1]//,/}; do
        [[ $file != /* && /$file/ != */../* && -f $file ]]
        git ls-files --error-unmatch -- "$file" >/dev/null
    done
done
[[ $count == 34 ]]
echo "Verified agent routes for $count stories"
