# Third-party notices

## PSXRecomp

This repository references PSXRecomp as a Git submodule at `external/psxrecomp`.

- Project: https://github.com/RetroPortingToolKit/psxrecomp
- Pinned commit: `2a4824fcb897cb635438958f0c8cffb5a27df656`
- License: PolyForm Noncommercial License 1.0.0
- License text at the pinned revision: https://github.com/RetroPortingToolKit/psxrecomp/blob/2a4824fcb897cb635438958f0c8cffb5a27df656/LICENSE
- Additional permissions: https://github.com/RetroPortingToolKit/psxrecomp/blob/master/PERMISSIONS.md

The license and any applicable additional permissions are provided by the upstream project. Read and comply with them before using or distributing the framework. The PSXRecomp license does not grant rights in the original JoJo game or any game-specific code/assets from other repositories.

The PSXRecomp submodule is not a license grant for the native JoJo port. See `docs/migration/UPSTREAM-PERMISSION-REQUEST.md` and the upstream JoJo project's `NOTICE.md`.

## Downstream PSXRecomp compatibility patch

This repository includes `patches/psxrecomp/windows-msvc-static-assert.patch`, a small downstream source patch applied to the pinned PSXRecomp checkout for Windows/MSVC compilation. It only relocates an existing compile-time assertion in `runtime/src/main.cpp`; it does not change runtime behavior. The upstream framework remains governed by its own PolyForm Noncommercial License 1.0.0, and the patch does not grant any rights to the JoJo game or the separate reserved JoJo native port.
