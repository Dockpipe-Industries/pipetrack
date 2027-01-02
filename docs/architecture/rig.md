# Offline rig ledger

Run `pipetrack --project trace` in a writable copy of a [fixture](../../tests/fixtures/rig).
The command reads the active revision in project.json and the simulated devices
in rig.json. It replaces ledger.json atomically after dispatch. It never opens a
device, evaluates a project script or writes project data.

At 48 kHz and 960 ticks per quarter the 120 BPM examples advance 25 frames per
tick. Simultaneous operations run in fault, release, control, attack order.
Clip IDs distinguish overlapping notes. Controls use their one-based source
position within a project revision. Retunes include both IDs. Keep controls and
faults in ascending tick order, retaining source order for ties.

Each route owns one MIDI channel and 1–8 voice slots. An attack takes the first
free slot. A matching release frees only that clip. A removed endpoint stays
offline until reset. Both operations silence owners and clear modulation.
A final panic releases any surviving notes. Lost, offline and unmapped commands
have observed frame -1. Other observations add route latency and signed drift
in parts per million, truncating fractional frames toward zero.

Pitch uses equal temperament relative to A4 at 440 Hz. Parameter 128 bends the
route by up to 1200 cents either way. CV maps MIDI 36–96 to 0–5 V at 1 V/octave.
An out-of-range bend leaves the previous voice pitch intact. Parameter 74 sets
a 0–3.3 V PWM target from 0–127. Each update samples the previous response
before setting the next target. The filter retains 99% of the error per frame.
Both readings pass through an ideal 12-bit ADC. Loopback returns one signed
impulse per actual gate edge after a fixed frame delay. This models timing,
without synthesizing audio or measuring real hardware.

The ledger holds 1–128 rows across up to eight devices and 64 fault commands.
Overflow preserves the prefix, sets overflow and returns failure after cleanup.
Invalid configuration fails before replacing an earlier trace.

## Regression cases

- **unison** plays a chord, adds a second C on voice four, refuses an extra
  voice and releases the two Cs independently across a second route's gate.
- **triplets** descends from C5 through C4 to A3 at 8,000-frame intervals.
- **whistle** sustains A5 for four bars, bends to B5 and returns while sweeping
  the filter. The first 100-frame response is 264 mV.
- **faults** combines loss, removal, reset, an unbound track and a lost release.
- **overflow** keeps one A4 attack and reports a truncated trace.

The native and rig workflows compare every byte against the checked-in compact
JSON. Review changes to event order, reasons, units and values before updating
any expectation. Keep each test in a fresh directory to exclude stale output.
