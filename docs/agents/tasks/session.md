# Session, editing and time

Keep one authoritative session. Store musical intent, clip positions, tempo
and meter changes, automation, source identities and asset references.
Resolve machine-local ports, trust and calibration separately. Round-trip
unknown and unavailable destinations without silently changing assignments.

Give each edit an undo boundary. Test save, interruption, recovery, relink and
reopen against a versioned fixture. Opening a project leaves scripts and
hardware disarmed. Views submit commands and consume bounded snapshots.

Keep sample time, musical ticks and monotonic deadlines distinct. Specify
rounding, event ordering, loop boundaries and invalidation on seek. A virtual
clock test should include a tempo change, a note spanning the loop boundary
and cancellation with pending output. Account for each onset and release.

Never block the audio callback on I/O, UI, memory allocation or logging.
Define queue capacity, overload behavior and panic handling. Report actual
timing distributions and missed deadlines separately from logical replay.
