# Embedded devices and calibration

Keep the eight-jack prototype separate from the proposed 24-port rack module.
Check the board revision, serial versus native USB, pin capabilities, rail
limits, external circuitry and actual connections. A saved map is a proposal
until validated against the current board. Never infer a pin from wire color.

1. Simulate resource collisions, conflicting directions, queue overflow,
   clock loss, disconnect and panic. Check idle levels and gate timing.
2. Distinguish simulation, streamed execution, volatile RAM loading and
   persistent installation. A connected board is not permission to reset,
   enroll, drive outputs or change firmware. Scope work to the selected
   device and authorized operation. Establish recovery before deployment.
3. For authorized calibration, record disconnected and loaded voltages,
   reference pitch, instrument mode, range, residual error and latency
   separately per output. Reject extrapolation beyond measured bounds.
   A range check cannot establish electrical safety or pitch accuracy.
4. Keep the last verified mapping available for recovery. Report board,
   firmware, adapter, input load and measurement method with the results.

Use shared board packages and coordinate generic device management with
[CE-100](https://github.com/Dockpipe-Industries/dockpipe/issues/542).
Hardware manufacturing and distribution are separate decisions.
