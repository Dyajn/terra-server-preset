# Builds Terra (Bukkit) from master, because there is no released 26.3 build.
# Terra's build bundles the Overworld, ReimagEND and Tartarus packs into the jar.
# Origen is fetched separately (it is a community fork, not part of Terra).
param(
    [string] $TerraRef = 'master',
    [switch] $SkipOrigen
)

$ErrorActionPreference = 'Stop'
$root   = Split-Path -Parent $MyInvocation.MyCommand.Path
$build  = Join-Path $root 'build'
$tools  = Join-Path $root 'tools'
$server = Join-Path $root 'server'
$src    = Join-Path $build 'Terra'

$null = New-Item -ItemType Directory -Force -Path $build

# ---------- prerequisites ----------
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "git is required" }
$javaHome = Join-Path $tools 'java25'
if (-not (Test-Path (Join-Path $javaHome 'bin\java.exe'))) {
    throw "JDK 25 not found at $javaHome - run bootstrap.ps1 first (Terra compiles with --release 25)"
}

# ---------- clone / update ----------
if (Test-Path (Join-Path $src '.git')) {
    Write-Host "Updating Terra checkout..." -ForegroundColor Cyan
    git -C $src fetch --depth 1 origin $TerraRef | Out-Null
    git -C $src checkout FETCH_HEAD 2>&1 | Out-Null
} else {
    Write-Host "Cloning Terra ($TerraRef)..." -ForegroundColor Cyan
    git clone --depth 1 --branch $TerraRef https://github.com/PolyhedralDev/Terra.git $src
}
$commit = git -C $src rev-parse --short HEAD
Write-Host "Terra commit: $commit" -ForegroundColor Green

# ---------- build ----------
Write-Host "Building (first run downloads ~1 GB of Gradle/Minecraft artefacts, 5-15 min)..." -ForegroundColor Cyan
$env:JAVA_HOME = $javaHome
$env:GRADLE_USER_HOME = Join-Path $build 'gradle-home'
Push-Location $src
try {
    & (Join-Path $src 'gradlew.bat') ':platforms:bukkit:shadowJar' --no-daemon --console=plain
    if ($LASTEXITCODE -ne 0) { throw "Gradle build failed" }
} finally { Pop-Location }

$jar = Get-ChildItem (Join-Path $src 'platforms\bukkit\build\libs') -Filter '*shaded.jar' |
       Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $jar) { throw "No shaded jar produced" }

$pluginDir = Join-Path $server 'plugins'
$null = New-Item -ItemType Directory -Force -Path $pluginDir
Copy-Item $jar.FullName $pluginDir -Force
Write-Host "Installed $($jar.Name)" -ForegroundColor Green

# ---------- Origen ----------
if (-not $SkipOrigen) {
    $packDir = Join-Path $pluginDir 'Terra\packs\Origen'
    Write-Host "Fetching Origen..." -ForegroundColor Cyan
    $zip = Join-Path $build 'origen.zip'
    Invoke-WebRequest -Uri 'https://codeload.github.com/awakcon1234/terra-origen/zip/refs/heads/main' -OutFile $zip -UseBasicParsing
    $tmp = Join-Path $build 'origen-tmp'
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive $zip $tmp -Force
    $packYml = Get-ChildItem $tmp -Recurse -Filter 'pack.yml' | Select-Object -First 1
    if (-not $packYml) { throw "Origen pack.yml not found in archive" }
    Remove-Item $packDir -Recurse -Force -ErrorAction SilentlyContinue
    $null = New-Item -ItemType Directory -Force -Path $packDir
    Copy-Item (Join-Path $packYml.DirectoryName '*') $packDir -Recurse -Force
    Write-Host "Origen staged at plugins\Terra\packs\Origen" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done. Start the server once so Terra dumps its bundled packs and creates plugins\Terra," -ForegroundColor Yellow
Write-Host "then follow README.md 'After first boot' to point the overworld at ORIGEN."
