[CmdletBinding()]
param(
    [switch]$SkipToolChecks
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$SubmodulePath = Join-Path $RepoRoot "external/psxrecomp"
$ExpectedCommit = "2a4824fcb897cb635438958f0c8cffb5a27df656"

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command not found on PATH: $Name"
    }
}

Require-Command "git"

$ToolchainDir = $env:PSXRECOMP_TOOLCHAIN_DIR
if (-not $ToolchainDir) { $ToolchainDir = $env:RETCOMM_TOOLCHAIN_DIR }
if ($ToolchainDir) {
    $ToolchainBin = Join-Path $ToolchainDir "bin"
    if (Test-Path -LiteralPath $ToolchainBin) {
        $env:PATH = "$ToolchainBin;$env:PATH"
    }
}

Write-Host "[JOJO] Repository: $RepoRoot"
Write-Host "[JOJO] Initializing pinned PSXRecomp submodule..."
& git -C $RepoRoot submodule update --init --recursive -- external/psxrecomp
if ($LASTEXITCODE -ne 0) {
    throw "git submodule update failed with exit code $LASTEXITCODE"
}

if (-not (Test-Path -LiteralPath (Join-Path $SubmodulePath "runtime/runtime.cmake"))) {
    throw "PSXRecomp runtime/runtime.cmake is missing. The submodule checkout is incomplete."
}
if (-not (Test-Path -LiteralPath (Join-Path $SubmodulePath "recompiler/CMakeLists.txt"))) {
    throw "PSXRecomp recompiler/CMakeLists.txt is missing. The submodule checkout is incomplete."
}

$ActualCommit = (& git -C $SubmodulePath rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) {
    throw "Could not read the PSXRecomp submodule HEAD."
}
if ($ActualCommit -ne $ExpectedCommit) {
    throw "PSXRecomp revision mismatch. Expected $ExpectedCommit, got $ActualCommit. Do not build against an unreviewed framework revision."
}

Write-Host "[JOJO] PSXRecomp revision verified: $ActualCommit"

if (-not $SkipToolChecks) {
    foreach ($tool in @("cmake", "ninja")) {
        Require-Command $tool
        Write-Host ("[JOJO] " + $tool + ":")
        & $tool --version
        if ($LASTEXITCODE -ne 0) {
            throw "$tool --version failed."
        }
    }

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
            if ($Candidate.Source -notmatch '(?i)[\\/] (msys64|msys2|msys|cygwin64|cygwin|devkitPro)[\\/]'.Replace(' ','')) {
                $PythonExe = $Candidate.Source
                break
            }
        }
    }
    if (-not $PythonExe) {
        throw "No Windows-native Python 3 found. Install Python from python.org or set PSXRECOMP_PYTHON."
    }
    Write-Host "[JOJO] Python: $PythonExe"
    & $PythonExe --version
    if ($LASTEXITCODE -ne 0) { throw "Python version check failed." }

    if (-not (Get-Command clang -ErrorAction SilentlyContinue) -and
        -not (Get-Command gcc -ErrorAction SilentlyContinue) -and
        -not (Get-Command cl -ErrorAction SilentlyContinue)) {
        throw "No supported C/C++ compiler was found. Install the PSXRecomp Windows toolchain (Clang/MinGW) or Visual Studio C++ Build Tools."
    }
}

Write-Host ""
Write-Host "[JOJO] Dependency checkout is ready."
Write-Host "[JOJO] This script does not build the JoJo game: game-specific source integration is permission-gated and is not included in this repository yet."
