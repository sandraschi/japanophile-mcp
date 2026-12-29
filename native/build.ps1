# Builds dist\japanophile-mcp-<version>-setup.exe: webapp, frozen backend, smoke tests, NSIS.
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $false
$Root = Split-Path -Parent $PSScriptRoot
$RepoName = "japanophile-mcp"
$OperatorPort = 11359  # same value as BACKEND_PORT in src\backend.rs and the CSP in tauri.conf.json
$Triple = "x86_64-pc-windows-msvc"
$ResourceDir = "$PSScriptRoot\resources"
$DevDir = "$PSScriptRoot\binaries"
$Version = (Get-Content "$PSScriptRoot\tauri.conf.json" -Raw | ConvertFrom-Json).version
New-Item -ItemType Directory -Force -Path $ResourceDir, $DevDir | Out-Null

Write-Host "=== $RepoName $Version Tauri release build ===" -ForegroundColor Cyan

# The large vocabulary database ships in the installer: a Git LFS pointer would build a crippled app.
if ((Get-Item "$Root\data\kanji.db").Length -lt 100MB) { throw "data\kanji.db is not the real file - run: git lfs pull" }

Write-Host "-> [1/4] Building frontend..." -ForegroundColor Yellow
Push-Location "$Root\webapp"
npm ci --silent 2>$null
if ($LASTEXITCODE -ne 0) { throw "npm ci failed" }
$oldBase = $env:VITE_API_BASE
$env:VITE_API_BASE = "http://127.0.0.1:$OperatorPort"
npm run build
$buildExit = $LASTEXITCODE
$env:VITE_API_BASE = $oldBase
if ($buildExit -ne 0) { throw "Frontend build failed" }
Pop-Location

Write-Host "-> [2/4] PyInstaller backend..." -ForegroundColor Yellow
Push-Location $Root
$pyiExe = "$Root\.venv\Scripts\pyinstaller.exe"
if (-not (Test-Path $pyiExe)) { throw "pyinstaller missing - run: uv sync --group dev" }
$src = "$Root\dist\$RepoName-backend.exe"
Remove-Item $src -Force -ErrorAction SilentlyContinue
$ErrorActionPreference = "Continue"  # PyInstaller logs to stderr
& $pyiExe "$Root\$RepoName-backend.spec" --clean --noconfirm --log-level WARN
$pyiExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
if ($pyiExit -ne 0) { throw "PyInstaller failed with exit code $pyiExit" }
Pop-Location

Write-Host "-> [3/4] Testing and embedding backend..." -ForegroundColor Yellow
$sizeMB = (Get-Item $src).Length / 1MB
if ($sizeMB -lt 50) { throw "Backend exe is only $([math]::Round($sizeMB, 1)) MB - data files are missing" }
# A free port: with a fixed one, another program could answer in our place.
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$listener.Start(); $testPort = $listener.LocalEndpoint.Port; $listener.Stop()
$errLog = "$Root\dist\pyi-crash.log"
# Its own data folder, so that the test does not touch the installed app's progress.
$oldLocal = $env:LOCALAPPDATA
$testLocal = Join-Path $env:TEMP "japanophile-build-test"
New-Item -ItemType Directory -Force -Path $testLocal | Out-Null
$env:LOCALAPPDATA = $testLocal
$testProc = $null
try {
    $testProc = Start-Process -FilePath $src -ArgumentList "--port", "$testPort" -WindowStyle Hidden -PassThru -RedirectStandardError $errLog
    $healthy = $false
    for ($i = 0; $i -lt 40 -and -not $testProc.HasExited -and -not $healthy; $i++) {
        Start-Sleep -Seconds 2
        try { $healthy = (Invoke-WebRequest "http://127.0.0.1:$testPort/health" -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200 } catch { }
    }
    if (-not $healthy) { throw "Frozen backend does not answer /health:`n$(Get-Content $errLog -Raw)" }
    foreach ($route in "/api/help", "/api/vocab/search?query=neko", "/api/language/html/grammar", "/games/kanji-table.html") {
        Invoke-WebRequest "http://127.0.0.1:$testPort$route" -UseBasicParsing -TimeoutSec 20 | Out-Null
        Write-Host "  GET $route -> 200" -ForegroundColor Green
    }
    $diag = Invoke-RestMethod "http://127.0.0.1:$testPort/api/webapp/diagnose" -TimeoutSec 20
    if (-not $diag.success) { throw "diagnose_webapp reports broken pages in the frozen backend" }
    & "$Root\.venv\Scripts\python.exe" "$Root\scripts\smoke_stdio.py" $src --stdio
    if ($LASTEXITCODE -ne 0) { throw "Frozen backend failed the stdio MCP handshake" }
} finally {
    if ($testProc -and -not $testProc.HasExited) { taskkill.exe /F /T /PID $testProc.Id | Out-Null }  # a onefile exe is two processes
    $env:LOCALAPPDATA = $oldLocal
}
Copy-Item $src "$ResourceDir\$RepoName-backend.exe" -Force
Copy-Item $src "$DevDir\$RepoName-backend-$Triple.exe" -Force

Write-Host "-> [4/4] Tauri NSIS bundle..." -ForegroundColor Yellow
Push-Location $PSScriptRoot
$env:Path = "$env:USERPROFILE\.cargo\bin;$env:Path"
Remove-Item Env:CARGO_TARGET_DIR -ErrorAction SilentlyContinue
$ErrorActionPreference = "Continue"  # cargo logs to stderr
npx --yes "@tauri-apps/cli@2" build --bundles nsis
$tauriExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
if ($tauriExit -ne 0) { throw "Tauri build failed with exit code $tauriExit" }
Pop-Location
$shell = "$PSScriptRoot\target\release\$RepoName-native.exe"
if ([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($shell)).Contains("VCRUNTIME140.dll")) {
    throw "$shell needs VCRUNTIME140.dll and would not start on a clean PC (see .cargo\config.toml)"
}

$setup = "$Root\dist\$RepoName-$Version-setup.exe"
Copy-Item "$PSScriptRoot\target\release\bundle\nsis\Japanophile MCP_${Version}_x64-setup.exe" $setup -Force
Write-Host "=== Built $setup ===" -ForegroundColor Green
