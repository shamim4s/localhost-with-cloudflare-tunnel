
# Cloudflare Quick Tunnel
# Expose localhost:3000 without API key or domain

$LocalUrl = "http://localhost:3000"

# Check local application
try {
    Invoke-WebRequest $LocalUrl -TimeoutSec 5 -UseBasicParsing | Out-Null
    Write-Host "Local application is running." -ForegroundColor Green
}
catch {
    Write-Host "ERROR: localhost:3000 is not running!" -ForegroundColor Red
    exit 1
}

# Check cloudflared
if (-not (Get-Command cloudflared -ErrorAction SilentlyContinue)) {
    Write-Host "Installing cloudflared..." -ForegroundColor Yellow

    winget install --id Cloudflare.cloudflared -e --accept-source-agreements --accept-package-agreements

    Write-Host "Restart PowerShell and run this script again."
    exit
}

Write-Host "Starting Cloudflare Quick Tunnel..." -ForegroundColor Cyan
Write-Host "Waiting for public URL..." -ForegroundColor Yellow

cloudflared tunnel --url $LocalUrl
