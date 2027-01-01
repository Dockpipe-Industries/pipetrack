# Virtual transport

Run `pipetrack --project replay` in a folder containing the example project.
The expected result is two matched releases. No samples, voltages or MIDI
messages leave the process. Each clip currently represents one note interval.
The transport counts note instances, without reading audio or applying automation.

## Time and ordering

One quarter note is 960 ticks. A tempo change applies from its tick onward.
Accumulate tick deltas multiplied by integer microseconds per quarter. Divide
by 960 million for whole seconds, then convert the remainder at the selected
sample rate. Round down once. The inverse selects the greatest tick mapped
to or before the requested frame. Events that collapse to zero frames fail
preparation. The virtual monotonic clock advances only by accepted frames,
including count-in. Its origin remains independent of musical position.

The transport owns an immutable prepared timeline during playback. Use a new
timeline for a changed revision. Sort edges by frame, release before onset, then
clip ID. Independent slots keep unisons separate. Process the half-open range
from the current frame to the next block boundary. Lookahead is one block.
A caller splits a block at the loop end. Crossing that boundary without splitting
fails before changing state. The loop silences remaining notes and returns to
the start. Pause, stop, restart, seek and loop changes invalidate queued tickets.
Resume and seek suppress orphan releases and never reconstruct past onsets.

## Bounds and measurement

Prepare at most 512 edges ahead of playback. Accept 1–4096 frames per block.
The 65th edge in one block stops playback and clears held slots. The command
limits a run to 4096 blocks. The SDK also limits work per invocation. These
capacity limits do not guarantee every dense input fits that execution budget.

The lifecycle test checks a triplet, a tempo boundary at frame 24000, a
100000-beat interval at 44.1 kHz, releases coincident with new notes, count-in,
stale work and a note crossing a loop. Eight passes alternate 127 and 1024
frames and must deliver exactly 24 releases with no forced cleanup. A separate
65-onset test requires an explicit overflow and 64 forced releases.

For future native audio qualification at 48 kHz with 128-frame blocks, target
p99 scheduling work below 667 microseconds, worst case below 2667 microseconds,
p99 dispatch jitter below 250 microseconds, zero missed deadlines, underruns,
unexpected overflows or stuck notes, and less than one frame of timeline
rounding error. Collect median, p95, p99 and maximum against an independent
monotonic clock. The virtual tests measure logical ordering and drift only.
No real-time callback, allocation guarantee or host timing result is claimed.
