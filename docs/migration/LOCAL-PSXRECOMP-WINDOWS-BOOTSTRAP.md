# Local PSXRecomp Windows bootstrap

This is a practical Windows experiment while permission to reuse the separate native JoJo port's reserved game-specific source is pending.

It creates a temporary PSXRecomp game project in the user's LocalAppData workspace, not inside this repository. It uses the user's own CUE/BIN disc image, extracts the boot executable locally, generates C code locally, and builds the normal PSXRecomp SDL runtime.

## Important distinction

This is **not yet the JoJo Native port integrated into JOJO-Recompiled**. It is a clean PSXRecomp-generated baseline used to test whether the selected JoJo disc revision can be generated and booted with the pinned framework on Windows.

No extracted game files or generated game C are committed to this repository by this script. For the native runtime to find its boot program, the extracted boot EXE is copied into the ignored `build/jojo-psxrecomp-runtime/` output beside the runtime, preserving the relative path from `game.toml`; it is not added to source control. The generated game C and original project remain in the temporary workspace. The original CUE/BIN remains at its supplied path and is not copied. Do not push the temporary workspace or `build/` output to a public repository.

## Requirements

- Windows x64.
- Your own legally obtained JoJo PS1 disc image as a valid US `.cue` resolving to `SLUS_010.60`, with all referenced `.bin` files beside it.
- Git for Windows (provides Bash), Python 3, CMake, Ninja.
- The PSXRecomp Windows Clang/MinGW toolchain, or a working supported C/C++ toolchain in the current shell.
- The PSXRecomp submodule initialized at the reviewed commit.

## Automated baseline coverage

The migration branch's Windows workflow checks the local PowerShell script's syntax, applies both tracked MSVC compatibility patches to the pinned PSXRecomp checkout, and verifies that the scaffold is configured for `SLUS_010.60` and the selected Windows Python interpreter. It also generates a small synthetic PS-X EXE from PSXRecomp's in-tree cycle-test program, runs the game code generator on that test program, and attempts to configure/link this repository's optional native runtime target without using a commercial disc or proprietary BIOS.

That synthetic build is a framework smoke test only. It does not verify JoJo-specific code, game boot, gameplay, controller mapping, audio, or 60 FPS. The local commercial-disc bootstrap remains a separate step because the CUE/BIN file exists only on the user's PC.

## Run

From PowerShell at the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/verify-psxrecomp-dependency.ps1
powershell -ExecutionPolicy Bypass -File scripts/build-local-psxrecomp.ps1 -DiscCue "D:\Games\JoJo\JoJo.cue"
```

By default the generated project is written beneath:

```text
%LOCALAPPDATA%\JOJO Recompiled\psxrecomp-workspace\jojo-hftf-local-<timestamp>
```

The original disc remains at its supplied path. The setup extracts the boot executable and generates game C in the local workspace. The script checks that the detected boot executable is the US revision `SLUS_010.60` used by the native JoJo port. The full disc is not copied into this repository. The script also regenerates the framework's bundled MIT-licensed OpenBIOS C backend locally so the runtime has a redistributable BIOS implementation to link; it does not require or copy a proprietary BIOS dump.

To use a different temporary location:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build-local-psxrecomp.ps1 -DiscCue "D:\Games\JoJo\JoJo.cue" -WorkspaceRoot "D:\JOJO-Local-Builds"
```

## What success proves

A successful build proves only that the local project was generated and the Windows runtime compiled. You must still launch it and check:

1. Cold boot reaches the expected game screen.
2. Menus and character selection respond to input.
3. A complete offline match starts and finishes.
4. Both player inputs work.
5. Effects, sound effects and music play correctly.
6. Stage/character changes and round transitions do not break.
7. Frame pacing and game speed are correct.

The build does not itself prove complete gameplay, accurate audio, or a stable 60 FPS target.

## Why this script does not copy the native port

The separate native JoJo repository's `NOTICE.md` says its own source code has no selected license and is reserved by the author. Until written permission is obtained, this experiment uses the PSXRecomp framework and the user's own local disc only. The script does not copy the native port's `src/game`, `src/hybrid`, extracted assets, music, or executable.

The PSXRecomp dependency has its own PolyForm Noncommercial License 1.0.0. The framework license does not grant rights to the JoJo game or to the native JoJo port.
