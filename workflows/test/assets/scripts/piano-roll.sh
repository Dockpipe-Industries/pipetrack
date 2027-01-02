# SPDX-License-Identifier: Apache-2.0
# Use the existing native invocation helper in an isolated song directory.
mkdir roll
cd roll
fixture="$root/tests/fixtures/rig/unison"
cp "$fixture/project.json" "$fixture/rig.json" .
cp project.json base.json
gesture="$root/tests/fixtures/editor/gesture.json"
cp "$gesture" gesture.json

# Move the selected pitches, including a delayed unison, from the same baseline.
run preview-roll 0
cmp base.json project.json
jq -es '.[0].revisions[0] as $source |
    ($source | (.clips[0,2,3] | .tick) += 480 | (.clips[0,2,3] | .note) += 2) == .[1]' \
    base.json preview.json >/dev/null
cp preview.json expected-preview.json
run preview-roll 0
cmp preview.json expected-preview.json
run apply-roll 1
jq -es '.[0].revisions[1] == .[1]' project.json preview.json >/dev/null
run replay 6
run undo 0
run open 0
cp project.json base.json
jq '.columns = 0 | .rows = 0' "$gesture" >gesture.json
run apply-roll 0
cmp base.json project.json
run redo 1

# Preview a trim, then invalidate the selection with an external file edit.
cp project.json base.json
jq '.action = "resize" | .columns = -1 | .rows = 0' "$gesture" >gesture.json
run preview-roll 1
jq -e '[.clips[].duration] == [720,960,720,720,320,960]' preview.json >/dev/null
jq '.revisions[1].clips[1].note = 65' base.json >project.json
cp project.json external.json
run apply-roll reject
[[ $error == *"changed externally"* ]]
cmp project.json external.json
cp project.json base.json
run apply-roll 2
jq -e '.revisions[2].clips[1].note == 65' project.json >/dev/null

# Quantize one late note and preserve the other notes, including off-grid ones.
cp project.json base.json
jq '.action = "quantize" | .clip_ids = [4] | .columns = 0 | .rows = 0' "$gesture" >gesture.json
run preview-roll 2
jq -e '[.clips[].tick] == [480,0,480,720,640,0]' preview.json >/dev/null
run apply-roll 3
run undo 2
jq -e '.revisions[.cursor].clips[3].tick == 800' project.json >/dev/null

cp project.json base.json
cp preview.json expected-preview.json
for invalid in '.action = "transpose"' '.clip_ids = []' '.clip_ids = [1,1]' '.clip_ids = [1,99]' \
    '.grid_ticks = 0' '.columns = 100000001' '.rows = 62 | .clip_ids = [1,6]' \
    '.columns = -3' '.action = "resize" | .columns = -3 | .rows = 0'; do
    jq "$invalid" "$gesture" >gesture.json
    run preview-roll reject
    run apply-roll reject
    cmp base.json project.json
    cmp expected-preview.json preview.json
done

# Recreate the same selected changes from text and compare every playback event.
cp "$fixture/project.json" project.json
cp project.json base.json
cp "$gesture" gesture.json
run apply-roll 1
invoke 10 --project trace
[[ $status == 0 && -s ledger.json ]]
mv ledger.json gesture-ledger.json
jq '(.revisions[0].clips[0,2,3] | .tick) += 480 |
    (.revisions[0].clips[0,2,3] | .note) += 2' base.json >project.json
invoke 10 --project trace
[[ $status == 0 && -s ledger.json ]]
jq -es '.[0].revision == 1 and .[1].revision == 0 and
    (.[0].events | length) > 0 and
    (.[0] | del(.revision)) == (.[1] | del(.revision))' gesture-ledger.json ledger.json >/dev/null
