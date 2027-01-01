# Audio and recording

Separate device enumeration, channel selection and monitoring. Test mono,
stereo pairs, a quiet left channel, high digital inputs and changed channel
order. Show disconnected ports. Avoid feedback and unintended monitoring.

Validate graph order, channel masks, effects latency, sample rate negotiation,
buffer limits and disk backlog with deterministic sources. Preserve the
original takes through cuts, fades, comping and interrupted writes. Check
recorded positions against the expected timeline after compensation.

Compare mix and stem start samples, lengths, tails, channel order and peaks.
Offline export of hardware tracks requires captured or frozen returns.
Surface missing material. For a live loopback record device identity, sample
rate, block size, offsets, jitter, drift and underruns. Separate the measured
return from software scheduling predictions.
