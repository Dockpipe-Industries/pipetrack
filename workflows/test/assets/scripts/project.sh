# SPDX-License-Identifier: Apache-2.0
mkdir song
cd song
cp "$root/tests/fixtures/project.json" "$root/tests/fixtures/relink.json" .
cp project.json expected.json

run() {
    invoke 10 --project "$1"
    if [[ $2 == reject ]]; then
        [[ $status == 1 && -n $error ]]
    elif [[ $status != 0 || $output != "$2" || -n $error ]]; then
        echo "$1 expected $2, got $status [$output] [$error]" >&2
        exit 1
    fi
}

check_project() {
    jq -es 'length == 2 and .[0] == .[1]' expected.json project.json >/dev/null
}

run unknown-operation reject
check_project
for unit in 1 2 4 8 16; do
    jq --argjson unit "$unit" '.revisions[0].meters[0].unit = $unit' expected.json >project.json
    run save 0
    jq -e --argjson unit "$unit" '.revisions[0].meters[0].unit == $unit' project.json >/dev/null
done

jq '.revisions[0].meters[0].unit = 3' expected.json >invalid.json
cp invalid.json project.json
run save reject
cmp invalid.json project.json
cp expected.json project.json

run open 0
run replay 2
check_project
run save 0
jq '.version = 2 | .cursor = 0' "$root/tests/fixtures/project.json" >expected.json
check_project

run relink reject
printf 'small media fixture' >media-6
run relink 1
mv media-6 media-7
run resolve reject
jq '.media[0].slot = 7 | .ports[0].port = 9' "$root/tests/fixtures/relink.json" >relink.json
run relink 1
run resolve 1
run save 0
check_project

jq '.revisions[0] | .clips[0].note = 61' expected.json >edit.json
run autosave 1
check_project
cp autosave.json recovery.json
head -c 30 recovery.json >autosave.json
run recover reject
check_project
jq '.id = 43' recovery.json >autosave.json
run recover reject
check_project
cp recovery.json autosave.json
run recover 1
jq -s '.[0] | .cursor = 1 | .revisions[1] = (.revisions[0] | .clips[0].note = 61)' expected.json >revision.json
mv revision.json expected.json
check_project
run undo 0
run open 0
run replay 2
run undo reject
run redo 1
run redo reject
check_project

run undo 0
jq '.revisions[0] | .clips[0].note = 63' expected.json >edit.json
run edit 1
run redo reject
jq '.revisions[1].clips[0].note = 63' expected.json >revision.json
mv revision.json expected.json
check_project
jq '.revisions[1] | .clips[0].track_id = 999' expected.json >edit.json
run edit reject
jq '.revisions[1] | .armed = true' expected.json >edit.json
run edit reject
check_project
jq '.version = 99' expected.json >project.json
run open reject
