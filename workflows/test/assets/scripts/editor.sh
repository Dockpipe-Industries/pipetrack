# SPDX-License-Identifier: Apache-2.0
# Run in the isolated project contract directory with the same invoke helper.
mkdir editor
cd editor
cp "$root/tests/fixtures/rig/whistle/"{project,rig}.json .
cp project.json base.json

# Reject the whole batch when the last command is unknown.
jq '.changes[-1].action = "transpose"' "$root/tests/fixtures/editor/changes.json" >changes.json
run apply-clips reject
[[ $error == *"Unknown clip action"* ]]
cmp base.json project.json

cp "$root/tests/fixtures/editor/changes.json" .
run apply-clips 1
jq -e '
    .cursor == 1 and (.revisions | length) == 2 and
    .revisions[0].clips[0].duration == 15360 and
    (.revisions[0] | del(.clips)) == (.revisions[1] | del(.clips)) and
    [.revisions[1].clips[] | [.id, .tick, .duration, .note]] ==
        [[1,0,7680,81],[2,7680,3840,79],[3,12000,3840,79]]
' project.json >/dev/null
run undo 0
run trace 12
cmp ledger.json "$root/tests/fixtures/rig/whistle/expected.json"
run redo 1
run open 1

# An external edit without a cursor change must invalidate the old selection.
cp project.json base.json
jq '.revisions[1].tracks[1].route = 1 |
    .revisions[1].automation_points[0].value = 32 |
    .revisions[1].clips[1].note = 74' base.json >project.json
cp project.json external.json
printf '%s\n' '{"version":1,"changes":[{"action":"pitch","clip_id":3,"value":76,"new_id":0}]}' >changes.json
run apply-clips reject
[[ $error == *"changed externally"* ]]
cmp project.json external.json
cp project.json base.json
run apply-clips 2
run trace 16
cp ledger.json edited-ledger.json
jq '.revisions[1].clips[2].note = 76' external.json >project.json
run trace 16
jq -es '.[0].revision == 1 and .[1].revision == 2 and
    (.[0] | del(.revision)) == (.[1] | del(.revision))' ledger.json edited-ledger.json >/dev/null

# No-op keeps formatting and history byte-for-byte.
cp project.json base.json
run apply-clips 1
cmp project.json base.json
jq ".cursor = 0" base.json >project.json
cp project.json base.json
for invalid in '.changes[1].value = 128' '.changes[1].clip_id = 999' '.changes[0].new_id = 1' '.changes[0].value = 0'; do
    jq "$invalid" "$root/tests/fixtures/editor/changes.json" >changes.json
    run apply-clips reject
    cmp project.json base.json
done
printf '{' >project.json
run apply-clips reject
[[ $(<project.json) == '{' ]]
cp base.json project.json
run open 0

# Target just one simultaneous chord voice and leave its neighbours intact.
cp "$root/tests/fixtures/rig/unison/project.json" project.json
cp project.json base.json
printf '%s\n' '{"version":1,"changes":[{"action":"pitch","clip_id":2,"value":63,"new_id":0}]}' >changes.json
run apply-clips 1
jq -es '.[0].revisions[0] as $original |
    .[1].revisions[0] == $original and
    .[1].revisions[1] == ($original | .clips[1].note = 63)' base.json project.json >/dev/null
run undo 0
run open 0
