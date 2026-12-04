
# ==========================================
# Cloudflare Tunnel - Localhost:3000
# ==========================================

$LocalUrl = "http://localhost:3000"

# Paste your Cloudflare Tunnel Token here
$TunnelToken = "eyJhIjoiMGMwYTJjYTczYjZkMTFhMTkxYmZkN2Q5ZTIwNzcyODQiLCJ0IjoiMWQ1OTM0YWYtNzFkMi00YmExLThhNmEtMzJhZDYzOTg3NmQ3IiwicyI6Ik9HTXhZVGRoWmpndFl6aGtOeTAwTkdJd0xXRmxNREF0WldRMlpXRmtPR0l3TURZNCJ9"

# Check if cloudflared exists
$Cloudflared = Get-Command cloudflared -ErrorAction SilentlyContinue

if (-not $Cloudflared) {
    Write-Host "Installing cloudflared..." -ForegroundColor Yellow

    winget install --id Cloudflare.cloudflared -e --accept-source-agreements --accept-package-agreements

    $Cloudflared = Get-Command cloudflared -ErrorAction SilentlyContinue

    if (-not $Cloudflared) {
        Write-Host "Please restart PowerShell and run again."
        exit 1
    }
}

# Check local application
try {
    Invoke-WebRequest -Uri $LocalUrl -TimeoutSec 5 -UseBasicParsing | Out-Null
    Write-Host "Local application is running!" -ForegroundColor Green
}
catch {
    Write-Host "WARNING: localhost:3000 is not responding." -ForegroundColor Red
    Write-Host "Start your local application first."
    exit 1
}

# Validate token
if ($TunnelToken -eq "YOUR_CLOUDFLARE_TUNNEL_TOKEN") {
    Write-Host "Please configure your Tunnel Token." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Starting Cloudflare Tunnel..." -ForegroundColor Green
Write-Host "Local URL: $LocalUrl"
Write-Host "Press CTRL+C to stop."
Write-Host ""

# Run tunnel
$env:TUNNEL_TOKEN = $TunnelToken

try {
    & cloudflared tunnel run --token $env:TUNNEL_TOKEN
}
finally {
    Remove-Item Env:\TUNNEL_TOKEN -ErrorAction SilentlyContinue
}
