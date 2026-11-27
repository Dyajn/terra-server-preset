# Pre-generation runner â€” mcgen + Chunky, with hard limits
#
# DISABLED BY DEFAULT. It refuses to run unless ALLOW-PREGEN.txt exists in this folder.
# That marker is NOT created on the laptop; create it on the real server when you transfer.
#
# Three independent stops, so a run cannot go on forever:
#   1. RADIUS   - a bounded square, so there is a finite amount of work (primary stop)
#   2. DEADLINE - mcgen's own supervisor deadline (now + MaxHours)
#   3. WATCHDOG - this script pauses/flushes/kills mcgen if it is still running at MaxHours
#
# Usage (on the real server):
#   .\run-pregen.ps1 -Radius 3000 -MaxHours 6
#   .\run-pregen.ps1 -Radius 1500 -MaxHours 3 -Dimensions minecraft:overworld,minecraft:the_end

param(
    [int]      $Radius     = 3000,
    [double]   $MaxHours   = 6,
    [string[]] $Dimensions = @('minecraft:overworld'),
    [string]   $Heap       = '4G',
    [switch]   $Force
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$serverDir = Join-Path (Split-Path -Parent $here) 'server'
$mcgen = Join-Path $here 'mcgen.exe'
$jobPath = Join-Path $here 'job.json'
$logPath = Join-Path $here 'pregen.log'

# ---------- guard: disabled until explicitly enabled ----------
if (-not (Test-Path (Join-Path $here 'ALLOW-PREGEN.txt')) -and -not $Force) {
    Write-Host ""
    Write-Host "PREGEN IS DISABLED ON THIS MACHINE." -ForegroundColor Yellow
    Write-Host "Create $here\ALLOW-PREGEN.txt on the target server to enable it."
    Write-Host "(Override once with -Force if you really mean it.)"
    exit 2
}

if (-not (Test-Path $mcgen)) { throw "mcgen.exe not found at $mcgen" }
if (-not (Test-Path (Join-Path $serverDir 'paper-26.3.jar'))) { throw "server not found at $serverDir" }

# ---------- the real server must be stopped ----------
foreach ($port in 25566, 25575) {
    if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
        throw "Port $port is in use - stop the running server first."
    }
}

# mcgen rewrites server.properties (it may add rcon settings). Put it back afterwards.
$propsBackup = Join-Path $here 'server.properties.bak'
Copy-Item (Join-Path $serverDir 'server.properties') $propsBackup -Force

# ---------- build the job ----------
$javaPath = (Join-Path (Split-Path -Parent $here) 'tools\java25\bin\java.exe').Replace('\','/')
$deadline = (Get-Date).AddHours($MaxHours).ToString('yyyy-MM-ddTHH:mm:ss')
$job = [ordered]@{
    name         = "pregen-$Radius"
    server_dir   = $serverDir.Replace('\', '/')
    # Pinned deliberately: mcgen autodetects Java 21/24 on this machine and Paper 26.3 needs 25.
    java         = $javaPath
    jvm_args     = @("-Xms$Heap", "-Xmx$Heap")
    server_jar   = 'paper-26.3.jar'
    world        = [ordered]@{
        name               = 'world'
        level_type         = 'minecraft:normal'
        seed               = '-8548022160636226609'
        generator_settings = @{}
        recreate           = $false          # never delete the world
    }
    server_properties = @{}                   # leave our tuned values alone
    pregen       = [ordered]@{
        enabled        = $true
        dimensions     = $Dimensions
        shape          = 'square'
        radius         = $Radius
        center         = @(0, 0)
        quiet_interval = 30
    }
    supervisor   = [ordered]@{
        restart_on_crash     = $false
        deadline             = $deadline
        heartbeat_minutes    = 15
        probe_seconds        = 90
        boot_timeout_seconds = 900            # Terra pack load alone is 10-25s
        stall_alert_minutes  = 30
    }
    rcon         = [ordered]@{ host = '127.0.0.1'; port = 25575; password = '' }
}
$job | ConvertTo-Json -Depth 8 | Set-Content -Path $jobPath -Encoding UTF8

Write-Host ""
Write-Host "Radius : $Radius blocks ($([math]::Round(($Radius*2/16)*($Radius*2/16))) chunks approx)"
Write-Host "Dims   : $($Dimensions -join ', ')"
Write-Host "Deadline: $deadline  (max $MaxHours h)"
Write-Host "Job    : $jobPath"
Write-Host ""

# ---------- preflight ----------
Write-Host "Running mcgen preflight..." -ForegroundColor Cyan
& $mcgen check $jobPath 2>&1 | Tee-Object -FilePath $logPath -Append
if ($LASTEXITCODE -ne 0) {
    Copy-Item $propsBackup (Join-Path $serverDir 'server.properties') -Force
    throw "mcgen check failed - see $logPath"
}

# ---------- run with a watchdog ----------
Write-Host "Starting generation (watchdog at $MaxHours h)..." -ForegroundColor Cyan
$proc = Start-Process -FilePath $mcgen -ArgumentList @('run', $jobPath) -PassThru `
        -RedirectStandardOutput $logPath -RedirectStandardError "$logPath.err"

$limit = (Get-Date).AddHours($MaxHours)
$stopped = $false
while (-not $proc.HasExited) {
    Start-Sleep -Seconds 30
    if ((Get-Date) -gt $limit -and -not $stopped) {
        Write-Host "HARD LIMIT reached - pausing and flushing..." -ForegroundColor Yellow
        & $mcgen stop $jobPath 2>&1 | Tee-Object -FilePath $logPath -Append
        $stopped = $true
        if ($proc.WaitForExit(180000)) { break }
        Write-Host "mcgen did not exit - terminating." -ForegroundColor Red
        try { $proc.Kill() } catch {}
        break
    }
}

# ---------- restore ----------
Copy-Item $propsBackup (Join-Path $serverDir 'server.properties') -Force
Remove-Item $propsBackup -Force

Write-Host ""
if ($proc.HasExited) {
    Write-Host "Finished. mcgen exit code: $($proc.ExitCode)" -ForegroundColor Green
} else {
    Write-Host "Ended by watchdog." -ForegroundColor Yellow
}
Write-Host "Log: $logPath"
Write-Host ""
Write-Host "Progress is resumable - re-running continues where it stopped."
