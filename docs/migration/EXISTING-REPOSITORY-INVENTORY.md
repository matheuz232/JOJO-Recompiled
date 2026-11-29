# Existing Repository Inventory for Native Windows Migration

Baseline inspected: `main` at commit `5c29d450cd92375176f37c0bf105b0bd85c2ebc3`.
Migration branch: `migration/jojo-native-windows`.

This is a source-tree/CMake inventory, not a claim that every listed subsystem is production-ready.

## Existing Windows foundation

The current repository already has a Windows-specific executable and presentation host:

- `src/app_win32/main.cpp`
- `src/app_win32/presentation_host.cpp/.h`
- `src/platform/windows/controller_win32.cpp/.h`

CMake builds `JOJO-Recompiled.exe` on WIN32 and defines tests for Windows image selection, presentation, and controller input. This is a useful starting point for a minimal host, but it must be reviewed against the native port's actual runtime interfaces rather than assumed to be directly compatible.

## Candidate components to preserve

| Component | Existing paths | Migration treatment |
| --- | --- | --- |
| Windows app/window and presentation | `src/app_win32/*` | Candidate host shell; inspect and adapt to PSXRecomp runtime |
| Windows controller input | `src/platform/windows/*` | Candidate input adapter; map to native port's PS1 pad contract |
| Disc image/media reading | `src/core/disc_image.*`, `disc_media.*` | Keep only if native port does not already provide an equivalent and tests pass |
| ISO9660 and SYSTEM.CNF | `src/core/iso9660.*`, `ps1_system_cnf.*` | Candidate utility; avoid duplicate disc pipeline |
| PS-X EXE / installation tooling | `src/core/ps1_exe.*`, `ps1_installation.*`, `ps1_executable_loader.*` | Candidate development/validation tools, not necessarily shipping runtime |
| Test and CI foundation | `tests/*`, `.github/workflows/build.yml` | Preserve useful tests and extend Windows CI |

## Experimental execution path to retire from the shipping path

The current project contains its own CPU/R3000A reference executor, memory bus, partial BIOS/HLE, and boot runtime:

- `src/core/mips_decoder.*`
- `src/core/r3000a_reference_executor.*`
- `src/core/ps1_memory_bus.*`
- `src/core/ps1_hle_bios.*`
- `src/core/ps1_boot_runtime.*`

These are valuable historical work, diagnostics, test references, and possible behavioral cross-checks. Do not merge them with PSXRecomp as a second competing game execution engine. Keep them out of the final executable unless a specific, justified compatibility role is identified.

## Defer from the first offline release

The current tree also contains optional systems that are not required to make the original game playable:

- Online/session/network protocol: `network_protocol.*`, `network_transport.h`, `online_session.*`
- Rollback: `rollback.*`
- Mod infrastructure: `mod_*.*`, `native_mod_loader.*`, `src/mod_api/*`
- Training/custom gameplay helpers: `training.*`

Do not delete these immediately. Leave them in the historical codebase, but remove them from the minimal shipping target until the offline game passes the acceptance gates. Revisit them after a stable baseline exists.

## Next source-level audit

Before changing CMake or moving files:

1. Inspect the native port's `JoJoPS1/CMakeLists.txt`, `shell/build-host.sh`, `shell/README.md`, `hybrid/*`, and `platform/*`.
2. Identify the exact platform-neutral C/C++ source list and all macOS-only Swift/Metal/CoreAudio/AppKit dependencies.
3. Compare the native port's pad, audio, GPU-frame, game-folder, and disc-file interfaces with this repository's Win32 host.
4. Determine whether the PSXRecomp runtime's current pinned revision builds under the Windows toolchain in CI.
5. Only then implement the narrowest adapter layer and add a Windows integration test.

## Current conclusion

This repository is not an empty shell: it already has a Windows executable host, input support, disc utilities, CMake, and a broad test suite. The native port can potentially replace the experimental game execution path while the existing Windows host and selected utilities are retained. Actual reuse must be decided file-by-file after compatibility and rights review.
