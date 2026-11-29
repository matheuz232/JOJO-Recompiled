# JoJo Native Windows Migration

Status: planning / compatibility audit. This document does not claim that the native port has been integrated or that a Windows build exists.

## Objective

Turn this repository into a Windows x64 native build of JoJo's Bizarre Adventure: Heritage for the Future (PS1), using the existing JoJo HFTF native port and its PSXRecomp-based runtime as the technical reference/base where legally authorized.

The first release target is a reproducible offline game build. A stable 60 FPS presentation target must be measured and validated; it is not assumed to be achieved merely by compiling.

Online play, matchmaking, rollback netcode, mod distribution, launchers, and cosmetic extras are explicitly out of scope until the offline game is playable and validated.

## Repositories under consideration

- Existing project: https://github.com/matheuz232/JOJO-Recompiled
- Native JoJo port: https://github.com/MenuuTUX/jojo-hftf-native
- PS1 recompilation framework: https://github.com/RetroPortingToolKit/psxrecomp

## Important rights and licensing gate

Do not copy, vendor, submodule, publish, or redistribute the native JoJo port's game-specific source until its author has granted the necessary permission in writing. Its NOTICE currently states that the project's own code has all rights reserved and that no license has been selected. A public GitHub repository or the ability to click Fork is not a grant of redistribution rights.

Do not include copyrighted game disc images, extracted assets, BIOS files, or other proprietary game data in this repository or its releases. Require users to provide their own legally obtained game data unless separately authorized.

The PSXRecomp framework has its own PolyForm Noncommercial License 1.0.0 and additional permissions. Review and satisfy those terms independently; they do not grant rights to the JoJo port or the original game.

Until permissions are resolved, work in this branch is limited to independent architecture, compatibility research, build-system scaffolding, and components already owned by this repository.

## Migration principles

1. Preserve the current `main` branch and all historical branches. This work happens on `migration/jojo-native-windows`.
2. Do not replace the existing project wholesale. Audit each existing subsystem and retain only components with passing tests and a clear role in the Windows target.
3. Prefer the native JoJo port's game-specific implementation over reimplementing the same game behavior, once authorized and technically audited.
4. Use PSXRecomp's supported Windows x64 toolchain/runtime rather than porting the macOS Swift/Metal shell.
5. Replace the macOS shell with a small Windows host/presentation layer. Keep game emulation/recompilation separate from windowing, input, audio output, and frame presentation.
6. Avoid maintaining two competing CPU/game execution paths in the final product. Existing experimental emulator modules may remain in history or diagnostic tools, but the shipping path must be unambiguous.
7. Keep all game data external to source control.

## Initial component disposition

| Area | Initial decision | Required verification |
| --- | --- | --- |
| PSXRecomp runtime and code generation | Candidate primary runtime | Windows build, exact upstream revision, license compliance |
| Native JoJo game-specific code | Preferred game implementation, permission-gated | Written permission, provenance, build reproducibility, coverage |
| Native port's Swift/Metal shell | Do not port as-is | Replace with Windows host; preserve only platform-neutral contracts |
| Existing JOJO C++/CMake infrastructure | Audit and selectively retain | Build/tests, ownership, duplicate responsibilities |
| Existing disc/ISO/CUE/PS-X EXE tools | Candidate to retain | Tests, compatibility with native port's expected extraction/index format |
| Existing Windows UI/launcher | Defer | Only retain if it materially helps the minimal game host |
| Online/multiplayer | Deferred | Offline gameplay, input determinism, timing and audio stable first |

## Milestones and acceptance gates

### M0 — Rights, provenance, and reproducible source
- Obtain written permission for any reuse/distribution of native JoJo port code.
- Record exact upstream commit IDs and license/notice files for every dependency.
- Define which files are original to this repository and which are imported.
- Keep proprietary game data out of Git.

Exit gate: legal permission and provenance are clear enough for the intended development and distribution model.

### M1 — Windows x64 build baseline
- Reproduce the PSXRecomp toolchain build on Windows x64.
- Create a minimal Windows host without Swift, AppKit, Metal, or macOS-only frameworks.
- Confirm clean configure/build from a fresh checkout.
- Add CI for Windows x64.

Exit gate: CI builds the host and runtime reproducibly; this does not yet mean the game is playable.

### M2 — Boot and presentation
- Load user-provided game data through the supported game-data path.
- Reach boot/logo/title/menu reliably.
- Present frames correctly with a documented refresh/pacing policy.
- Capture logs and frame dumps for regressions.

Exit gate: repeatable cold boot to title/menu on Windows.

### M3 — Offline gameplay
- Complete character selection and enter a real match.
- Validate player input, both sides, round transitions, hit effects, animation, and match end.
- Validate sound effects, music/XA, pause/menu behavior, and memory-card behavior if supported.
- Test multiple characters and stages, not just one scripted route.

Exit gate: a complete offline match can be played repeatedly without a known blocking failure.

### M4 — Performance and 60 FPS target
- Measure actual presentation rate and emulation/game timing separately.
- Avoid speeding up game logic to force a counter to show 60.
- Verify stable frame pacing on a documented Windows PC configuration.
- Record frame-time percentiles, dropped frames, audio underruns, and synchronization behavior.
- If the PS1 game logic is authored around a different refresh cadence, preserve correct game timing while using a suitable presentation strategy; do not silently alter simulation speed.

Exit gate: measured and repeatable 60 FPS presentation with correct game speed, audio synchronization, and no material gameplay regressions on the target configuration.

### M5 — Release hardening
- Clean install and first-run test.
- User-supplied game-data validation and actionable errors.
- Crash logs and version/build metadata.
- Document supported hardware, limitations, and legal notices.

Only after M5 should online play or other optional features be planned.

## Immediate next actions

1. Request written permission from the native port author covering modification, integration into this repository, and the intended distribution of binaries/source.
2. Inventory the native port's source tree and identify every macOS-only dependency and every platform-neutral module.
3. Inventory this repository's existing Windows, disc-loading, runtime, and test infrastructure.
4. Build a compatibility matrix and a minimal Windows-host design before moving source files.
5. After permission, pin upstream revisions and integrate incrementally with a clean build/test after each subsystem.

## Non-goals for this migration phase

- Online multiplayer, rollback, matchmaking, servers, accounts.
- A new elaborate launcher or storefront.
- Bundling game discs, extracted game assets, or proprietary BIOS files.
- Claiming complete gameplay or 60 FPS before the acceptance gates above pass.
