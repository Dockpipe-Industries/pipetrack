# SPDX-License-Identifier: Apache-2.0
mkdir take
cd take
fixture="$root/tests/fixtures/rig/unison"
cp "$fixture/project.json" "$fixture/rig.json" .
cp project.json base.json
take="$root/tests/fixtures/editor/take.json"
cp "$take" take.json
run record-take 1
run open 1
run replay 9
jq -es '.[0].revisions[0] as $original |
    .[1].revisions[0] == $original and
    (.[1].revisions[1] | .clips = .clips[:6]) == $original and
    [.[1].revisions[1].clips[6:][] | [.id,.track_id,.tick,.duration,.note]] ==
    [[7,1,1920,1280,60],[8,1,1920,960,67],[9,1,2240,320,60]]' \
    base.json project.json >/dev/null
invoke 10 --project trace
[[ $status == 0 ]]
jq -e '[.events[] | select(.clip >= 7) | [.kind,.clip,.tick]] ==
    [["on",7,1920],["on",8,1920],["on",9,2240],["off",9,2560],["off",8,2880],["off",7,3200]]' \
    ledger.json >/dev/null
run undo 0
run replay 6
cp project.json base.json
for invalid in 'del(.events[5])' '.events[3].note = 61' '.events[0].on = false' \
    '.events[1].clip_id = 7' '.events[4].clip_id = 9' '.events[3].tick = 319' \
    '.events[3].tick = 320' '.track_id = 999' '.start_tick = 99999999' \
    '.events[0,5].clip_id = 1' '.events[0,5].note = 128'; do
    jq "$invalid" "$take" >take.json
    run record-take reject
    cmp project.json base.json
done
run redo 1
run replay 9
