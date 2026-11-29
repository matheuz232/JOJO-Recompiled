[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$DiscCue,

    [string]$WorkspaceRoot = "",

    [switch]$SkipFrameworkPin
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ExpectedFrameworkCommit = "2a4824fcb897cb635438958f0c8cffb5a27df656"
$ExpectedBootExe = "SLUS_010.60"
$Framework = Join-Path $RepoRoot "external/psxrecomp"
$SetupScript = Join-Path $Framework "tools/new_project_layout/setup_project.ps1"

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command not found on PATH: $Name"
    }
}

Require-Command "git"
Require-Command "bash"

$CuePath = (Resolve-Path -LiteralPath $DiscCue).Path
if ([IO.Path]::GetExtension($CuePath) -ine ".cue") {
    throw "Pass the .cue file belonging to your own legally obtained PS1 copy. The PSXRecomp disc probe expects CUE/BIN."
}

if (-not (Test-Path -LiteralPath (Join-Path $Framework "runtime/runtime.cmake"))) {
    throw "The PSXRecomp submodule is missing. Run scripts/verify-psxrecomp-dependency.ps1 first."
}
if (-not (Test-Path -LiteralPath $SetupScript)) {
    throw "PSXRecomp's Windows project setup script is missing."
}

if (-not $WorkspaceRoot) {
    if (-not $env:LOCALAPPDATA) {
        throw "LOCALAPPDATA is unavailable. Pass -WorkspaceRoot explicitly."
    }
    $WorkspaceRoot = Join-Path $env:LOCALAPPDATA "JOJO Recompiled\psxrecomp-workspace"
}
New-Item -ItemType Directory -Force -Path $WorkspaceRoot | Out-Null
$WorkspaceRoot = (Resolve-Path -LiteralPath $WorkspaceRoot).Path

$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ProjectSlug = "jojo-hftf-local-$Stamp"
$ProjectRoot = Join-Path $WorkspaceRoot $ProjectSlug
if (Test-Path -LiteralPath $ProjectRoot) {
    throw "Local build folder already exists: $ProjectRoot"
}

# Use the official Windows project scaffold. It extracts only the boot
# executable locally by default; it does not copy the full disc into Git.
$ToolchainDir = $env:PSXRECOMP_TOOLCHAIN_DIR
if (-not $ToolchainDir) { $ToolchainDir = $env:RETCOMM_TOOLCHAIN_DIR }
if ($ToolchainDir) {
    $ToolchainBin = Join-Path $ToolchainDir "bin"
    if (Test-Path -LiteralPath $ToolchainBin) {
        $env:PATH = "$ToolchainBin;$env:PATH"
        $Clang = Join-Path $ToolchainBin "clang.exe"
        $Clangxx = Join-Path $ToolchainBin "clang++.exe"
        if ((Test-Path -LiteralPath $Clang) -and (Test-Path -LiteralPath $Clangxx)) {
            $env:CC = $Clang
            $env:CXX = $Clangxx
        }
    }
}

Require-Command "cmake"
Require-Command "ninja"

# Match the framework setup script's preference for a Windows-native Python.
# The setup script invokes the literal command "python", so put the selected
# interpreter first on PATH instead of only exporting PSXRECOMP_PYTHON.
$PythonExe = $env:PSXRECOMP_PYTHON
if ($PythonExe) {
    if (-not (Test-Path -LiteralPath $PythonExe)) {
        throw "PSXRECOMP_PYTHON does not exist: $PythonExe"
    }
}
elseif (Get-Command "py" -ErrorAction SilentlyContinue) {
    $ResolvedPython = (& py -3 -c "import sys; print(sys.executable)" 2>$null)
    if ($LASTEXITCODE -eq 0 -and $ResolvedPython) {
        $PythonExe = ([string]$ResolvedPython).Trim()
    }
}
if (-not $PythonExe) {
    foreach ($Candidate in @(Get-Command python -All -CommandType Application -ErrorAction SilentlyContinue)) {
        if ($Candidate.Source -notmatch '(?i)[\\/](msys64|msys2|msys|cygwin64|cygwin|devkitPro)[\\/]') {
            $PythonExe = $Candidate.Source
            break
        }
    }
}
if (-not $PythonExe) {
    throw "No Windows-native Python 3 found. Install Python from python.org or set PSXRECOMP_PYTHON."
}
$PythonDir = Split-Path -Parent $PythonExe
$env:PATH = "$PythonDir;$env:PATH"
$env:PSXRECOMP_PYTHON = $PythonExe
Require-Command "python"
$ResolvedCommandPython = (Get-Command "python" -CommandType Application).Source
if ([IO.Path]::GetFullPath($ResolvedCommandPython) -ine [IO.Path]::GetFullPath($PythonExe)) {
    throw "The 'python' command does not resolve to the selected Windows interpreter: $ResolvedCommandPython"
}
& $PythonExe -c "import sys; assert sys.version_info.major == 3, sys.version"
if ($LASTEXITCODE -ne 0) {
    throw "The selected interpreter is not a working Python 3 executable: $PythonExe"
}

$CompilerFound = $false
foreach ($Compiler in @("clang", "gcc", "cl")) {
    if (Get-Command $Compiler -ErrorAction SilentlyContinue) {
        $CompilerFound = $true
        break
    }
}
if (-not $CompilerFound) {
    throw "No C/C++ compiler found. Activate the PSXRecomp Windows toolchain or a Visual Studio C++ Build Tools developer shell."
}

Write-Host "[JOJO] Creating a local PSXRecomp project outside the Git repository..."
$SetupArgs = @{
    Name = "JoJoHFTFLocal"
    Disc = $CuePath
    Dir = $WorkspaceRoot
    GithubRepo = $ProjectSlug
    BootExe = $ExpectedBootExe
    Players = 2
    NoRecompUi = $true
    NoNetplay = $true
    NoWizard = $true
    NoCi = $true
    NoFetchBoxart = $true
    NoGenerate = $true
    NoBuild = $true
    NoGithub = $true
    Yes = $true
    PsxrecompRef = "master"
    PsxrecompUrl = "https://github.com/RetroPortingToolKit/psxrecomp.git"
}
Push-Location $RepoRoot
try {
    & $SetupScript @SetupArgs
    if ($LASTEXITCODE -ne 0) {
        throw "PSXRecomp project setup failed with exit code $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}

if (-not (Test-Path -LiteralPath $ProjectRoot)) {
    throw "PSXRecomp setup did not create the expected project folder: $ProjectRoot"
}

$ProbePath = Join-Path $ProjectRoot "disc_probe.json"
if (-not (Test-Path -LiteralPath $ProbePath)) {
    throw "PSXRecomp could not identify the supplied CUE. Check that the CUE and all referenced BIN files are valid."
}
$DiscProbe = Get-Content -LiteralPath $ProbePath -Raw | ConvertFrom-Json
$DetectedBootExe = [string]$DiscProbe.boot_exe
if ($DetectedBootExe -ine $ExpectedBootExe) {
    throw "This migration targets the US PS1 executable $ExpectedBootExe. The supplied disc resolved to '$DetectedBootExe'. No game code was generated."
}

# Guard the marker used by the generated runtime target. A disc can be
# correctly detected while a stale/default template name still makes the
# subsequent Windows build look for the wrong generated dispatch file.
$ProjectCmakePath = Join-Path $ProjectRoot "CMakeLists.txt"
$ProjectCmake = Get-Content -LiteralPath $ProjectCmakePath -Raw
$ExpectedMarker = 'GEN_MARKER "generated/' + $ExpectedBootExe + '_dispatch.c"'
if (-not $ProjectCmake.Contains($ExpectedMarker)) {
    throw "Generated CMakeLists.txt does not reference the expected boot executable marker: $ExpectedMarker"
}

$ProjectFramework = Join-Path $ProjectRoot "psxrecomp"
if (-not $SkipFrameworkPin) {
    Write-Host "[JOJO] Pinning the local project to the reviewed framework revision..."
    & git -C $ProjectFramework fetch origin $ExpectedFrameworkCommit
    if ($LASTEXITCODE -ne 0) { throw "Could not fetch framework commit $ExpectedFrameworkCommit" }
    & git -C $ProjectFramework checkout --detach $ExpectedFrameworkCommit
    if ($LASTEXITCODE -ne 0) { throw "Could not check out framework commit $ExpectedFrameworkCommit" }

    # The scaffold first clones the current default branch. After moving the
    # superproject back to the reviewed SHA, realign every nested submodule to
    # the gitlinks recorded by that exact commit as well.
    & git -C $ProjectFramework submodule sync --recursive
    if ($LASTEXITCODE -ne 0) { throw "Could not sync pinned PSXRecomp submodule URLs" }
    & git -C $ProjectFramework submodule update --init --recursive
    if ($LASTEXITCODE -ne 0) { throw "Could not initialize the pinned PSXRecomp nested submodules" }

    & git -C $ProjectRoot add psxrecomp
    if ($LASTEXITCODE -ne 0) { throw "Could not stage the pinned framework submodule" }

    $PinsFile = Join-Path $ProjectRoot "framework_pins.txt"
    $PinLines = @()
    if (Test-Path -LiteralPath $PinsFile) {
        $PinLines = @(Get-Content -LiteralPath $PinsFile | Where-Object { $_ -notmatch "^psxrecomp=" })
    }
    $PinLines = @("psxrecomp=$ExpectedFrameworkCommit") + $PinLines
    [IO.File]::WriteAllLines($PinsFile, $PinLines, ([System.Text.UTF8Encoding]::new($false)))
    & git -C $ProjectRoot add framework_pins.txt
    if ($LASTEXITCODE -ne 0) { throw "Could not stage framework_pins.txt" }

    & git -C $ProjectRoot -c user.name="JOJO Local Builder" -c user.email="local-builder@invalid" commit -m "Pin PSXRecomp framework revision"
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "The local pin commit was not created. The checked-out submodule is still at $ExpectedFrameworkCommit."
    }
}

# The pinned PSXRecomp revision has an MSVC constexpr/lambda portability issue.
# This narrowly relocates the existing static_assert without changing behavior.
$WindowsPatch = Join-Path $RepoRoot "patches/psxrecomp/windows-msvc-static-assert.patch"
if (-not (Test-Path -LiteralPath $WindowsPatch)) {
    throw "Required PSXRecomp Windows compatibility patch is missing: $WindowsPatch"
}
& git -C $ProjectFramework apply --check $WindowsPatch
if ($LASTEXITCODE -ne 0) {
    throw "The PSXRecomp Windows compatibility patch does not match the pinned framework source."
}
& git -C $ProjectFramework apply $WindowsPatch
if ($LASTEXITCODE -ne 0) {
    throw "Could not apply the PSXRecomp Windows compatibility patch."
}

# The pinned GL renderer uses GCC-only __atomic builtins for one PGXP flag.
# Express the same release/acquire ordering with the C11 atomics API instead.
$WindowsAtomicsPatch = Join-Path $RepoRoot "patches/psxrecomp/windows-msvc-c11-atomics.patch"
if (-not (Test-Path -LiteralPath $WindowsAtomicsPatch)) {
    throw "Required PSXRecomp C11 atomics patch is missing: $WindowsAtomicsPatch"
}
& git -C $ProjectFramework apply --check $WindowsAtomicsPatch
if ($LASTEXITCODE -ne 0) {
    throw "The PSXRecomp C11 atomics patch does not match the pinned framework source."
}
& git -C $ProjectFramework apply $WindowsAtomicsPatch
if ($LASTEXITCODE -ne 0) {
    throw "Could not apply the PSXRecomp C11 atomics patch."
}

Write-Host "[JOJO] Applied the narrowly scoped MSVC compatibility patches to the temporary framework checkout."

Push-Location $ProjectRoot
try {
    Write-Host "[JOJO] Configuring PSXRecomp code-generation tools (CHD CLI disabled)..."
    $EmitterCmakeArgs = @(
        "-S", "psxrecomp/recompiler", "-B", "build-recompiler", "-G", "Ninja",
        "-DCMAKE_BUILD_TYPE=Release",
        "-DPSXRECOMP_ENABLE_CHD=OFF"
    )
    & cmake @EmitterCmakeArgs
    if ($LASTEXITCODE -ne 0) { throw "PSXRecomp emitter CMake configure failed with exit code $LASTEXITCODE" }

    Write-Host "[JOJO] Building PSXRecomp code-generation tools..."
    & cmake --build "build-recompiler" --target psxrecomp-game psxrecomp-bios --parallel
    if ($LASTEXITCODE -ne 0) { throw "PSXRecomp emitter build failed with exit code $LASTEXITCODE" }

    Write-Host "[JOJO] Regenerating the bundled, MIT-licensed OpenBIOS backend..."
    $PreviousBiosBuild = $env:PSXRECOMP_BIOS_BUILD
    $env:PSXRECOMP_BIOS_BUILD = "../build-recompiler"
    Push-Location $ProjectFramework
    try {
        & bash "tools/regen_bios.sh" "--config" "bios/OpenBIOS.toml"
        if ($LASTEXITCODE -ne 0) { throw "OpenBIOS C generation failed with exit code $LASTEXITCODE" }
    }
    finally {
        Pop-Location
        $env:PSXRECOMP_BIOS_BUILD = $PreviousBiosBuild
    }

    $OpenBiosFull = Join-Path $ProjectFramework "generated/OpenBIOS_full.c"
    $OpenBiosDispatch = Join-Path $ProjectFramework "generated/OpenBIOS_dispatch.c"
    if (-not (Test-Path -LiteralPath $OpenBiosFull) -or -not (Test-Path -LiteralPath $OpenBiosDispatch)) {
        throw "OpenBIOS generation did not produce its expected full and dispatch C files."
    }

    Write-Host "[JOJO] Generating a local game runtime from the supplied CUE..."
    & $PythonExe "psxrecomp/psxrecomp_cli.py" generate --config "game.toml" --project-root "." --disc $CuePath --no-toolchain-download
    if ($LASTEXITCODE -ne 0) { throw "PSXRecomp game generation failed with exit code $LASTEXITCODE" }

    $GeneratedDir = Join-Path $ProjectRoot "generated"
    $GeneratedDispatch = Join-Path $GeneratedDir ($ExpectedBootExe + "_dispatch.c")
    $GeneratedFull = @(Get-ChildItem -LiteralPath $GeneratedDir -Filter ($ExpectedBootExe + "_full_*.c") -File -ErrorAction SilentlyContinue)
    if (-not (Test-Path -LiteralPath $GeneratedDispatch) -or $GeneratedFull.Count -lt 1) {
        throw "PSXRecomp reported success but did not emit the expected $ExpectedBootExe dispatch file and full C shards."
    }
    Write-Host "[JOJO] Generated $($GeneratedFull.Count) full C shard(s) plus the expected dispatch file."
}
finally {
    Pop-Location
}

$BuildDir = Join-Path $RepoRoot "build/jojo-psxrecomp-runtime"
Write-Host "[JOJO] Configuring this repository's optional native PSXRecomp target..."
$CmakeArgs = @(
    "-S", $RepoRoot, "-B", $BuildDir, "-G", "Ninja",
    "-DCMAKE_BUILD_TYPE=Release",
    "-DJOJO_BUILD_PSXRECOMP_RUNTIME=ON",
    "-DJOJO_PSXRECOMP_ROOT=$ProjectFramework",
    "-DJOJO_PSXRECOMP_GAME_PROJECT=$ProjectRoot",
    "-DJOJO_PSXRECOMP_BOOT_EXE=$ExpectedBootExe",
    "-DPSX_RECOMP_UI=OFF",
    "-DPSX_NETPLAY=OFF",
    "-DPSX_REWIND=OFF",
    "-DPSX_ENABLE_VULKAN=OFF",
    "-DPSXRECOMP_REQUIRE_GAME_C=ON"
)
& cmake @CmakeArgs
if ($LASTEXITCODE -ne 0) { throw "JOJO-Recompiled PSXRecomp CMake configure failed with exit code $LASTEXITCODE" }

Write-Host "[JOJO] Building JOJO-Recompiled's native PSX runtime..."
& cmake --build $BuildDir --target jojo_psxrecomp_runtime --parallel
if ($LASTEXITCODE -ne 0) { throw "JOJO-Recompiled PSXRecomp runtime build failed with exit code $LASTEXITCODE" }

$RuntimeExe = Join-Path $BuildDir "JOJO-Recompiled-PSX.exe"
if (-not (Test-Path -LiteralPath $RuntimeExe)) {
    throw "The expected native runtime executable was not produced: $RuntimeExe"
}

$Executables = @(Get-ChildItem -LiteralPath $BuildDir -Filter "*.exe" -File -Recurse -ErrorAction SilentlyContinue)
Write-Host ""
Write-Host "[JOJO] Native runtime: $RuntimeExe"
Write-Host "[JOJO] Local game project (generated code stays here): $ProjectRoot"
if ($Executables.Count -gt 0) {
    Write-Host "[JOJO] Executable candidates:"
    $Executables | ForEach-Object { Write-Host ("  " + $_.FullName) }
}

Write-Host ""
Write-Host "This is a local PSXRecomp bootstrap build made from your own disc."
Write-Host "Generated game C remains in the LOCAL workspace. The build/ output stages the runtime executable, config, and extracted boot EXE; build/ and *.exe are Git-ignored."
Write-Host "The original CUE/BIN stays at the path you supplied and is not copied."
Write-Host "This does not import the reserved native JoJo source and does not yet prove full gameplay or 60 FPS."
