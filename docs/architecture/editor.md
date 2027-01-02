# Offline note editing

Use a writable copy of a project. Put the staged pipetrack executable on PATH.
From the checkout root, try a batch on the original whistle fixture.

```sh
song=$(mktemp -d)
cp tests/fixtures/rig/whistle/project.json tests/fixtures/rig/whistle/rig.json "$song/"
cp tests/fixtures/editor/changes.json "$song/"
cd "$song"
cp project.json base.json
pipetrack --project apply-clips
pipetrack --project trace
pipetrack --project undo
pipetrack --project redo
```

## One authoritative file

[project.json](../../tests/fixtures/rig/whistle/project.json) version 2 contains
the song ID, zero-based history cursor and up to 16 arrangement revisions.
The active arrangement is revisions[cursor]. Each clip currently describes one
note. Its stable positive ID selects it even in an overlapping unison. Keep
track IDs and references consistent. Preserve list order for simultaneous
events. Use relative project files and keep device bindings local.

An editor or agent can edit the file directly with no MCP connection. Validate
with `pipetrack --project open`. Use a temporary copy first. Direct edits to a
revision do not add an undo step. The clip command offers an undoable path.

## Batch format

Before starting edits, snapshot project.json byte-for-byte as base.json.
Keep this snapshot and changes.json local to the editing operation. Neither
belongs in song history. The version 1 [example batch](../../tests/fixtures/editor/changes.json)
runs in array order. Each change targets clip_id. Use absolute ticks at 960
ticks per quarter and integer pitches from 0 to 127.

| Action | Value | New ID |
| --- | --- | --- |
| move | New start tick | 0 |
| length | Positive duration | 0 |
| pitch | MIDI note number | 0 |
| split | Tick strictly inside the interval | Unique ID of the right note |
| duplicate | Start tick of the copy | Unique ID of the copy |

Later operations can target newly created notes. A batch accepts 1–64 changes
and at most 32 KiB. It leaves track automation at its original ticks. Invalid
operations, missing IDs, media clips and invalid arrangements fail the batch.
One successful change set appends one revision and discards redo history.
The saved JSON is compact. A net no-op preserves exact bytes and redo history.

## External edits and recovery

After a conflict, preserve the pending batch and review the external changes
before refreshing the snapshot and adjusting IDs. Even whitespace changes
invalidate the snapshot. The check before atomic replacement detects stale
edits but cannot lock out a writer racing the final rename. Serialize writes.
An invalid file stays untouched until its owner repairs it.

The native editor boundary is ClipEditor.Apply. A future PipeView gesture can
submit the same typed batch in memory. The current workflow is headless.
Do not run editing or Git I/O in the audio callback. Keep local undo independent
of Git saves. Exclude working snapshots, credentials, caches, device mappings
and generated ledgers from provider uploads.

## Preview and commit a piano roll selection

Use a fresh working directory. Place pipetrack on PATH and start from the
repository root. The [gesture](../../tests/fixtures/editor/gesture.json)
moves three selected notes up two semitones and right two sixteenth notes.

```sh
song=$(mktemp -d)
cp tests/fixtures/rig/unison/project.json tests/fixtures/editor/gesture.json "$song/"
cd "$song"
cp project.json base.json
pipetrack --project preview-roll
jq '.clips' preview.json
pipetrack --project apply-roll
pipetrack --project undo
```

Version 1 gestures address unique MIDI clip IDs. Columns increase to the
right. Rows increase down the keyboard. Each column is grid_ticks ticks
(1–3840). Each row is one semitone. For example, 240 ticks is a sixteenth
and 320 ticks is an eighth-note triplet at 960 ticks per quarter.

- `move` changes onset and pitch, preserving off-grid timing and duration.
- `resize` changes duration by the column delta. Set rows to zero.
- `quantize` rounds the onset to the nearest grid point, ties forward.
  Set both deltas to zero. Length and track automation stay fixed.

Preview always starts from base.json and writes the active arrangement to
preview.json. Ignore any previous preview if the command fails. Cancel by
discarding the preview. Applying recomputes the gesture from the baseline
and appends at most one undo step. Never use preview.json as a project.
Refresh the baseline after a successful commit. A stale baseline rejects
the entire selection. An edit to one selected note cannot silently clamp
another note at a MIDI or timeline boundary.

## Optional PipeKit integration check

The [native check](../../tests/pipekit/PianoRollCanvas.pipe) feeds logical
coordinates through PipeKit canvas axes and a captured pointer into the
same PianoRoll.Preview used by the standalone app. This is a Linux x64
geometry and input test. It does not open a desktop window.

Use the [PipeKit consumer handoff](https://github.com/Dockpipe-Industries/pipekit/blob/07b0a5d62cdf9861a017764e7114f44ef8547d30/docs/features/consumer.md)
with the e25c0648 SDK. Stage these inputs from one approved, cold-installed
development graph under the ignored bin/kit-probe directory.

- app/ contains pipelang.json, pipelang.lock.json, local.pem and local.floor
  from the independent consumer. Keep signing keys out of this directory.
- cache/ contains its offline package cache.
- flat/ contains the matching PipeKit.Controls@0.1.5 development manifest
  and managed src/ files. Refresh CanvasAxis.pipe and CanvasGesture.pipe
  there as changes arrive. Do not copy nested forms or styles into src/.

Run `"$DOCKPIPE_BIN" --workflow-file workflows/kit-probe/config.yml`.
The probe uses the build workflow's pinned SDK, writes a disposable
pipelang.local.json, verifies the selected publisher, path and lock, and
executes the test. The production project lock and installer are independent.
The probe is excluded from normal CI and packaging until a published graph
can replace this local rehearsal.

## Overdub a finished note take

Start from the unison fixture above. Copy the current project.json to
base.json and the [take fixture](../../tests/fixtures/editor/take.json)
to take.json, then run `pipetrack --project record-take`. Use
`pipetrack --project replay` to verify nine balanced notes. Undo returns
to six. A complete take creates one undo step.

Version 1 accepts normalized note edges on one track. Supply a positive,
unused clip_id for every attack and reuse it only on its matching release.
The note number must agree. Events are ordered by nondecreasing ticks,
relative to start_tick. Equal-pitch notes can overlap and release in either
order. The arrangement limit is 256 clips including existing material.
An unmatched edge, invalid track or stale base rejects the entire take.

This offline input has no MIDI port, recording clock, velocity or controller
stream. The caller supplies project ticks and note instance IDs. Preserve
raw performance data separately until the project supports those fields.
