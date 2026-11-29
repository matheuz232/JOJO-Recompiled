# PSXRecomp dependency

The migration branch now pins the same PSXRecomp commit used by the public JoJo HFTF native port:

- Submodule path: `external/psxrecomp`
- Upstream: https://github.com/RetroPortingToolKit/psxrecomp
- Pinned revision: `2a4824fcb897cb635438958f0c8cffb5a27df656`
- Upstream game-port pin: `MenuuTUX/jojo-hftf-native/framework_pins.txt`

The dependency is a Git submodule, not a copied vendor tree. Initialize it with:

```powershell
git submodule update --init --recursive -- external/psxrecomp
powershell -ExecutionPolicy Bypass -File scripts/verify-psxrecomp-dependency.ps1
```

## Why this revision

Pinning the exact revision currently used by the native JoJo project avoids silently mixing different runtime and code-generation versions during the first compatibility investigation. Updating it requires an intentional review and test.

## Windows path

PSXRecomp's runtime CMake exposes the SDL-based desktop runtime. Its Windows documentation describes Windows x64 builds and recommends the supplied Clang/MinGW toolchain for release parity. The JoJo native port's root CMake config creates a normal `psx-runtime` game target; its custom Swift/Metal shell is an optional, separate hosted-runtime path.

This means the first Windows experiment should build the normal SDL runtime, not port the Swift/Metal shell. The runtime already owns the PS1 CPU/device timing, GPU, CD-ROM, SPU and controller model. The Windows application layer should only be replaced when the normal runtime has been built and tested.

Useful upstream documentation:

- https://github.com/RetroPortingToolKit/psxrecomp/blob/master/docs/GETTING_STARTED.md
- https://github.com/RetroPortingToolKit/psxrecomp/blob/master/docs/BUILDING.md
- https://github.com/RetroPortingToolKit/psxrecomp/blob/master/runtime/runtime.cmake

## License

The pinned PSXRecomp revision contains a PolyForm Noncommercial License 1.0.0. This framework license is separate from all rights in the JoJo-specific source and the original PlayStation game. The framework license does not grant permission to copy the native JoJo port's game-specific code, assets, extracted executable, or audio.

The project must comply with the license and include the license terms/URL when distributing copies. Commercial use outside the license requires permission from the relevant copyright holders. See:

- https://github.com/RetroPortingToolKit/psxrecomp/blob/2a4824fcb897cb635438958f0c8cffb5a27df656/LICENSE
- https://github.com/RetroPortingToolKit/psxrecomp/blob/master/PERMISSIONS.md

## Current status

The framework submodule is pinned in this branch. The native JoJo game sources, generated game C, extracted disc files, music/XA data, and macOS shell have not been copied. The native port author has not yet granted the separate permission required by that repository's `NOTICE.md`.
