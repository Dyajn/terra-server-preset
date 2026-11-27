# Downloads every pinned component into .\server and verifies each SHA-256.
# Nothing third-party is stored in this repo; this fetches from the projects' own channels.
param(
    [switch] $SkipJava,
    [switch] $Force
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$server = Join-Path $root 'server'
$tools  = Join-Path $root 'tools'
$null = New-Item -ItemType Directory -Force -Path $server, (Join-Path $server 'plugins'), $tools

function Get-Java25 {
    param([string]$To)
    $zip = Join-Path $To 'jdk25.zip'
    if (-not (Test-Path $zip)) {
        Write-Host "Downloading Temurin JDK 25 (~135 MB)..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri 'https://api.adoptium.net/v3/binary/latest/25/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk' -OutFile $zip -UseBasicParsing
    }
    Write-Host "Extracting JDK 25..." -ForegroundColor Cyan
    Expand-Archive -Path $zip -DestinationPath (Join-Path $To 'jdk25') -Force
    $exe = Get-ChildItem (Join-Path $To 'jdk25') -Recurse -Filter java.exe |
           Where-Object { $_.FullName -match '\\bin\\java\.exe$' } | Select-Object -First 1
    return $exe.FullName
}

# ---------- Java ----------
$javaExe = $null
if (-not $SkipJava) {
    $existing = Join-Path $tools 'java25\bin\java.exe'
    if (Test-Path $existing) {
        $javaExe = $existing
    } else {
        $javaExe = Get-Java25 -To $tools
        # stable path for start.bat
        $jdkDir = Split-Path -Parent (Split-Path -Parent $javaExe)
        $link = Join-Path $tools 'java25'
        if (-not (Test-Path $link)) {
            try { New-Item -ItemType Junction -Path $link -Target $jdkDir | Out-Null }
            catch { Write-Host "Could not create junction; start.bat will need the real path: $javaExe" -ForegroundColor Yellow }
        }
    }
    Write-Host "Java: $javaExe" -ForegroundColor Green
}

# ---------- components ----------
$manifest = Get-Content (Join-Path $root 'manifest.json') -Raw | ConvertFrom-Json
$failed = @()
foreach ($e in $manifest) {
    $dest = Join-Path $server $e.target
    $null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest)

    if ((Test-Path $dest) -and -not $Force) {
        $have = (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower()
        if ($have -eq $e.sha256) { Write-Host ("  ok    {0}" -f $e.name) -ForegroundColor DarkGray; continue }
    }

    Write-Host ("  fetch {0} {1}" -f $e.name, $e.version) -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri $e.url -OutFile $dest -UseBasicParsing -Headers @{ 'User-Agent' = 'server-preset/1.0' }
        $got = (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower()
        if ($got -ne $e.sha256) {
            throw "hash mismatch: expected $($e.sha256), got $got"
        }
    } catch {
        Write-Host ("  FAIL  {0}: {1}" -f $e.name, $_.Exception.Message) -ForegroundColor Red
        $failed += $e.name
    }
}

# ---------- report ----------
Write-Host ""
if ($failed.Count -gt 0) {
    Write-Host "Some downloads failed: $($failed -join ', ')" -ForegroundColor Red
    Write-Host "Re-run bootstrap.ps1 -Force to retry."
    exit 1
}

Write-Host "Components installed." -ForegroundColor Green
Write-Host ""
Write-Host "Next:" -ForegroundColor Yellow
Write-Host "  1. .\build-terra.ps1        # Terra has no 26.3 release; it must be built"
Write-Host "  2. .\server\start.bat       # first boot generates configs and the world"
Write-Host "  3. In server\server.properties, set: eula=true (required), view-distance=8, simulation-distance=4"
Write-Host ""
Write-Host "Then see README.md 'After first boot' for the metapack step - without it the overworld"
Write-Host "uses the Overworld pack instead of Origen."
