# MIDI, sequencing and performance

Preserve track, port, channel, note instance, onset, release, controller and
bend range. Track source events separately from generated notes. Keep
program selection opt-in and use explicit spillover or rejection policies.
Show the musician why an event moved, changed pitch or could not play.

Use an original offline fixture with a held polyphonic pad, mono bass, two
pitch/gate voices, a delayed answer and a bent whistle. Exercise the following.

- Distinguish two DIN outputs on one USB controller. Reassign a missing port
  explicitly. Avoid duplicate routes and accidental MIDI thru feedback.
- Preserve written chord tones, unisons and octave crossings. Test sustain,
  legato, scarce voices, bends and resets, including two equal pitches that
  release independently. Compare per-part ledgers, not just total counts.
- Keep drum notes independent of clock. Select one clock source. Check restart,
  clock loss, half-time accents and a swept parameter over a sustained note.
- Replay accompaniment from live input deterministically with a stored seed.
  Bound script work, require explicit activation and release all outstanding
  notes on cancellation. A hung generator must leave transport responsive.

For physical qualification, report what was sent, measured and heard separately.
Never commit copyrighted performance material or personal session data.
