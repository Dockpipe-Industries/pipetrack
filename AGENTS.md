# PipeTrack contributor guide

PipeTrack is a standalone DAW and a consumer of PipeLang packages. It also
ships an optional DockPipe integration. Keep the app usable without DockPipe,
a network connection, an account or attached music hardware.

## Start here

1. Read [the task index](docs/agents/index.yaml). Match the task or PT identifier
   and read the listed files. Combine routes for work that crosses boundaries.
   Without a match, start with [ownership](docs/agents/core/ownership.md).
2. Check [epic #2](https://github.com/Dockpipe-Industries/pipetrack/issues/2)
   and the relevant child for prerequisites and acceptance criteria. PT identifiers
   are stable story codes, distinct from GitHub issue numbers.
3. Inspect the checkout, locks and affected workflows. Preserve unrelated edits.
   Check the README for implemented behavior. Plans and prototype recordings
   do not prove a capability ships.
4. Follow [validation](docs/agents/core/validation.md) and report the revision,
   exact commands, targets, results and remaining gaps. Update the index alongside
   new guidance. Keep this file short.

## Rules for every task

- Write application behavior in PipeLang and views in PipeView with PipeKit.
  Put new reusable library features in pipelang-packages by default. Consume
  pinned published versions. Keep C++ confined to native test and ABI fixtures.
- Keep code readable, with descriptive names, one statement per line and
  explicit failure, cancellation and cleanup paths. Keep work bounded.
- Start with offline fixtures. Project load, package installation and CI must
  never implicitly open devices, arm outputs, run project scripts or flash boards.
- Keep feature work on a branch targeting dev. Preserve protected promotion
  through staging to master. Never weaken a check to get a green build.
  Follow [SECURITY.md](SECURITY.md) for private reporting.

## Readability review

Write authored code for the next maintainer. Preserve blank lines between
logical sections. Do not compress or remove spacing that aids readability.
Apply the same standard to tests, examples, scripts and authored templates.

- Give each statement its own line. Separate guard clauses, setup, domain
  decisions, side effects and result handling. Keep related statements together.
- Name values for their purpose and units. Give repeated dimensions, limits
  and protocol values a single meaningful name where the language permits.
- Keep the main path easy to scan. Extract cohesive operations at the owning
  layer when supported. Preserve error, cancellation and cleanup behavior.
- When a declaration wraps, keep the first parameter on the declaration line
  and put each remaining parameter on its own indented line unless the language
  or required formatter dictates otherwise.
- Read the final diff method by method. Check names, spacing, control flow and
  contracts. Never remove structure to save tokens. Edit the source of generated
  code and verify its output.

## Typed domain values

When a property, parameter or result has a closed set of valid values, model
that set in its type. Use an enum, tagged union or validated value object.
A string or integer plus named constants still admits invalid values. Name
quantities and limits with typed constants and units.

Define each concept once at the lowest layer that owns its meaning and
serves its consumers. Look for the existing platform, SDK or package type
before adding another. Keep application choices out of the language core.
Distinguish a requested policy from its resolved state.

Parse external spellings and numeric codes at the configuration, CLI, JSON,
storage or ABI boundary. Preserve the wire format, reject unknown values
deliberately and handle typed cases exhaustively. Keep extensible identifiers
open. Test round trips, unknown input and cancellation where applicable.
Apply this rule to authored source, tests, examples and generators. Review
ownership and semantics even when automated checks pass.
