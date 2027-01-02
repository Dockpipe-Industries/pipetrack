#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
[[ $(jq -er .dockpipe_version dockpipe.config.json) == "$(jq -er .dockpipe.version dockpipe.lock.json)" ]]
for pipeline in .github/workflows/*.yml; do
    awk '/uses: [a-zA-Z0-9]/ {
        sub(/^.*uses: /, "")
        split($0, ref, "@")
        sub(/ .*/, "", ref[2])
        if (length(ref[2]) != 40 || ref[2] ~ /[^0-9a-f]/) {
            print "Pin external actions to a commit in " FILENAME
            exit 1
        }
    }' "$pipeline"
done
for pipeline in .github/workflows/{ci,codeql}.yml; do
    awk '/^  merge_group:$/ { getline; if ($0 == "    types: [checks_requested]") found=1 }
         END { exit !found }' "$pipeline"
done
