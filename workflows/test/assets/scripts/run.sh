#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
source tooling/host.sh
root=$(pwd -P)
sleep_bin=$(command -v sleep)
work=$(mktemp -d "$root/bin/tests.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "bin/$target.tar.gz" -C "$work"
[[ $(<"$work/target") == "$target" ]]
cd "$work"
if [[ $os == windows ]]; then
    pwsh.exe -NoProfile -NonInteractive -File "$root/workflows/test/assets/scripts/verify-machine.ps1" -Cpu "$cpu"
fi
app="$work/pipetrack$suffix"
"./pipetrack-pitch$suffix"
"./session-contract$suffix"
"./transport-contract$suffix"
"./transport-contract$suffix" --burst
"./transport-contract$suffix" --load

# Isolate the executable and enforce a wall clock limit even on hosts without timeout.
invoke() {
    local seconds=$1
    shift
    status=0
    "$executable" "$@" >stdout 2>stderr &
    local pid=$!
    (
        "$sleep_bin" "$seconds"
        kill -KILL "$pid" 2>/dev/null || true
    ) &
    local timer=$!
    wait "$pid" || status=$?
    kill "$timer" 2>/dev/null || true
    wait "$timer" 2>/dev/null || true
    output=$(<stdout)
    error=$(<stderr)
    output=${output%$'\r'}
    error=${error%$'\r'}
}

expect() {
    local code=$1 stdout=$2 stderr=$3
    shift 3
    invoke 5 "$@"
    if [[ $status != "$code" || $output != "$stdout" || $error != "$stderr" ]]; then
        echo "Unexpected launcher result for $*: $status [$output] [$error]" >&2
        exit 1
    fi
}

mkdir isolated
cp "$app" isolated/
(
    cd isolated
    executable="$PWD/pipetrack$suffix"
    unset DOCKPIPE_BIN
    export PATH=""
    expect 0 1 ""
    expect 2 "" "" --cancel-after-onset
    expect 1 "" "Live output is unsupported" --live
    invalid="Expected --offline, --live or --cancel-after-onset"
    expect 1 "" "$invalid" --invalid
    expect 1 "" "$invalid" --offline --live
    expect 0 1 "" --offline
)
executable=$app
source "$root/workflows/test/assets/scripts/project.sh"
source "$root/workflows/test/assets/scripts/editor.sh"
source "$root/workflows/test/assets/scripts/piano-roll.sh"
source "$root/workflows/test/assets/scripts/take.sh"
echo "Passed ten contracts on $target"
