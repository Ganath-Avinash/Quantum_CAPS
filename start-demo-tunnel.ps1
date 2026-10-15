<#
.SYNOPSIS
    Instantly hosts QxLabs via Cloudflare Tunnel for live demos to external users.
#>

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

$cloudflaredPath = Join-Path $scriptDir "tools\cloudflared.exe"

if (-not (Test-Path $cloudflaredPath)) {
    Write-Host "[!] cloudflared.exe not found at $cloudflaredPath. Downloading..." -ForegroundColor Yellow
    if (-not (Test-Path (Join-Path $scriptDir "tools"))) {
        New-Item -ItemType Directory -Path (Join-Path $scriptDir "tools") | Out-Null
    }
    curl.exe -L -o $cloudflaredPath "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe"
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "       QxLabs Instant Live Demo Tunnel Launcher           " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check Backend
Write-Host "[1/4] Checking Backend (port 8000)... " -NoNewline
$bStatus = curl.exe -s -o NUL -w "%{http_code}" http://localhost:8000/health
if ($bStatus -ne "200") {
    Write-Host "FAILED (HTTP $bStatus)!" -ForegroundColor Red
    Write-Host "Please start the backend first in a new terminal:" -ForegroundColor Yellow
    Write-Host "  cd backend; .\venv\Scripts\Activate; uvicorn main:app --reload --port 8000" -ForegroundColor White
    exit 1
}
Write-Host "OK! (HTTP 200)" -ForegroundColor Green

# 2. Check Frontend
Write-Host "[2/4] Checking Frontend (port 5173)... " -NoNewline
$fStatus = curl.exe -s -o NUL -w "%{http_code}" http://localhost:5173/
if ($fStatus -ne "200") {
    Write-Host "FAILED (HTTP $fStatus)!" -ForegroundColor Red
    Write-Host "Please start the frontend first in a new terminal:" -ForegroundColor Yellow
    Write-Host "  cd frontend; npm run dev -- --host" -ForegroundColor White
    exit 1
}
Write-Host "OK! (HTTP 200)" -ForegroundColor Green

# 3. Start Backend Tunnel
Write-Host "[3/4] Establishing Backend Tunnel..." -ForegroundColor Cyan
$backendErrLog = Join-Path $scriptDir "tools\tunnel-backend-err.log"
$backendOutLog = Join-Path $scriptDir "tools\tunnel-backend-out.log"
if (Test-Path $backendErrLog) { Remove-Item $backendErrLog -Force }
if (Test-Path $backendOutLog) { Remove-Item $backendOutLog -Force }

$backendProc = Start-Process -FilePath $cloudflaredPath -ArgumentList "tunnel --url http://localhost:8000" `
    -RedirectStandardError $backendErrLog -RedirectStandardOutput $backendOutLog -PassThru

$backendUrl = ""
$retries = 35
while ($retries -gt 0 -and [string]::IsNullOrEmpty($backendUrl)) {
    Start-Sleep -Seconds 1
    if (Test-Path $backendErrLog) {
        $lines = Get-Content $backendErrLog -ErrorAction SilentlyContinue
        $match = $lines | Select-String -Pattern 'https://[a-zA-Z0-9-]+\.trycloudflare\.com'
        if ($match) {
            $backendUrl = $match.Matches[0].Value
        }
    }
    $retries--
}

if (-not $backendUrl) {
    Write-Host "[X] Could not get Backend tunnel URL. Check $backendErrLog" -ForegroundColor Red
    if ($backendProc -and -not $backendProc.HasExited) { Stop-Process -Id $backendProc.Id -Force }
    exit 1
}

Write-Host "  -> Backend Public URL: $backendUrl" -ForegroundColor Green

# 4. Update frontend/.env with VITE_API_URL
$envPath = Join-Path $scriptDir "frontend\.env"
$originalEnvContent = ""
if (Test-Path $envPath) {
    $originalEnvContent = Get-Content $envPath -Raw
    $newEnvContent = ($originalEnvContent -split "`r?`n" | Where-Object { $_ -notmatch '^VITE_API_URL=' }) -join "`r`n"
    $newEnvContent = "VITE_API_URL=$backendUrl`r`n" + $newEnvContent
    Set-Content -Path $envPath -Value $newEnvContent
} else {
    Set-Content -Path $envPath -Value "VITE_API_URL=$backendUrl`r`n"
}
Write-Host "  -> Configured frontend/.env with VITE_API_URL" -ForegroundColor Green

# 5. Start Frontend Tunnel
Write-Host "[4/4] Establishing Frontend Tunnel..." -ForegroundColor Cyan
$frontendErrLog = Join-Path $scriptDir "tools\tunnel-frontend-err.log"
$frontendOutLog = Join-Path $scriptDir "tools\tunnel-frontend-out.log"
if (Test-Path $frontendErrLog) { Remove-Item $frontendErrLog -Force }
if (Test-Path $frontendOutLog) { Remove-Item $frontendOutLog -Force }

$frontendProc = Start-Process -FilePath $cloudflaredPath -ArgumentList "tunnel --url http://localhost:5173" `
    -RedirectStandardError $frontendErrLog -RedirectStandardOutput $frontendOutLog -PassThru

$frontendUrl = ""
$retries = 35
while ($retries -gt 0 -and [string]::IsNullOrEmpty($frontendUrl)) {
    Start-Sleep -Seconds 1
    if (Test-Path $frontendErrLog) {
        $lines = Get-Content $frontendErrLog -ErrorAction SilentlyContinue
        $match = $lines | Select-String -Pattern 'https://[a-zA-Z0-9-]+\.trycloudflare\.com'
        if ($match) {
            $frontendUrl = $match.Matches[0].Value
        }
    }
    $retries--
}

if (-not $frontendUrl) {
    Write-Host "[X] Could not get Frontend tunnel URL. Check $frontendErrLog" -ForegroundColor Red
    if ($backendProc -and -not $backendProc.HasExited) { Stop-Process -Id $backendProc.Id -Force }
    if ($frontendProc -and -not $frontendProc.HasExited) { Stop-Process -Id $frontendProc.Id -Force }
    if ($originalEnvContent) { Set-Content -Path $envPath -Value $originalEnvContent }
    exit 1
}

Write-Host ""
Write-Host "=================================================================" -ForegroundColor Green
Write-Host "                QxLabs Demo is LIVE and Ready!                   " -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Shareable Demo URL: " -NoNewline -ForegroundColor White
Write-Host "$frontendUrl" -ForegroundColor Yellow -BackgroundColor Black
Write-Host ""
Write-Host "  Backend API:        $backendUrl" -ForegroundColor Cyan
Write-Host "  Demo Credentials:   demo@qxlabs.ai / quantum123" -ForegroundColor White
Write-Host "  (Or click 'Quick Demo Login' on the auth screen)" -ForegroundColor Gray
Write-Host ""
Write-Host "  Keep this window OPEN during your demo." -ForegroundColor White
Write-Host "  Press Ctrl+C when you want to stop the tunnels." -ForegroundColor Gray
Write-Host "=================================================================" -ForegroundColor Green

try {
    while ($true) {
        Start-Sleep -Seconds 1
        if ($backendProc.HasExited -or $frontendProc.HasExited) {
            Write-Host "[!] One of the tunnels terminated." -ForegroundColor Yellow
            break
        }
    }
} finally {
    Write-Host "`nStopping tunnels and restoring original configuration..." -ForegroundColor Yellow
    if ($backendProc -and -not $backendProc.HasExited) {
        Stop-Process -Id $backendProc.Id -Force -ErrorAction SilentlyContinue
    }
    if ($frontendProc -and -not $frontendProc.HasExited) {
        Stop-Process -Id $frontendProc.Id -Force -ErrorAction SilentlyContinue
    }
    if ($originalEnvContent) {
        Set-Content -Path $envPath -Value $originalEnvContent
    }
    Write-Host "Cleaned up successfully." -ForegroundColor Green
}
