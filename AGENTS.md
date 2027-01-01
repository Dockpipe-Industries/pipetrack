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
