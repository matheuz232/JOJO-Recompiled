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

## Windows/MSVC compatibility patches

The pinned framework revision needs two narrowly scoped downstream source patches for the MSVC build:

1. `patches/psxrecomp/windows-msvc-static-assert.patch` moves an existing `static_assert` in `runtime/src/main.cpp` beside its `constexpr` declarations, outside a lambda. The assertion and diagnostic remain unchanged.
2. `patches/psxrecomp/windows-msvc-c11-atomics.patch` replaces two GCC-only `__atomic_*` calls in `runtime/src/gpu_gl_renderer.c` with the equivalent C11 `atomic_store_explicit` / `atomic_load_explicit` operations. The PGXP flag remains atomic with release/acquire ordering.

The root CMake target scopes MSVC's `/experimental:c11atomics` option to the C runtime sources that include `<stdatomic.h>`; it does not apply the experimental switch globally or to C++ sources. The PSXRecomp runtime itself is compiled as C++17, independently of the repository's C++20 core.

Both the Windows CI and local bootstrap apply both patches to a temporary/CI checkout of the pinned submodule before building. The submodule pointer remains pinned to the unmodified upstream commit; the patches are tracked separately in this repository.

To apply them manually from the repository root after initializing the submodule:

```powershell
git -C external/psxrecomp apply --check patches/psxrecomp/windows-msvc-static-assert.patch
git -C external/psxrecomp apply patches/psxrecomp/windows-msvc-static-assert.patch
git -C external/psxrecomp apply --check patches/psxrecomp/windows-msvc-c11-atomics.patch
git -C external/psxrecomp apply patches/psxrecomp/windows-msvc-c11-atomics.patch
```

These are downstream compatibility workarounds, not claims that upstream has merged the fixes. They are specific to the pinned framework source and must be revalidated if the pin changes.

## C++ language standard

The existing JOJO core targets use C++20. The PSXRecomp desktop runtime target is explicitly compiled as C++17, matching the framework's runtime baseline. This is necessary because C++20 changes the type of UTF-8 string literals to `char8_t`, while this pinned runtime has several interfaces that intentionally consume `std::string`. The target-scoped standard keeps the core's C++20 setting without leaking it into upstream runtime sources.

## Multi-config CMake version pin

The Windows MSVC smoke test uses Visual Studio's multi-config generator. The pinned PSXRecomp helper otherwise writes a single build-root `psx_game_version.txt` using a Debug/Release generator expression, which CMake rejects because the same output would receive different contents. Before including `runtime/runtime.cmake`, the root project pins `PSX_GAME_VERSION` to its own `PROJECT_VERSION`. This produces one stable stamp across configurations and keeps the runtime release identity tied to the project's version.

## License

The pinned PSXRecomp revision contains a PolyForm Noncommercial License 1.0.0. This framework license is separate from all rights in the JoJo-specific source and the original PlayStation game. The framework license does not grant permission to copy the native JoJo port's game-specific code, assets, extracted executable, or audio.

The project must comply with the license and include the license terms/URL when distributing copies. Commercial use outside the license requires permission from the relevant copyright holders. See:

- https://github.com/RetroPortingToolKit/psxrecomp/blob/2a4824fcb897cb635438958f0c8cffb5a27df656/LICENSE
- https://github.com/RetroPortingToolKit/psxrecomp/blob/master/PERMISSIONS.md

## Current status

The framework submodule is pinned in this branch. The native JoJo game sources, generated game C, extracted disc files, music/XA data, and macOS shell have not been copied. The native port author has not yet granted the separate permission required by that repository's `NOTICE.md`.
