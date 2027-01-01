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
