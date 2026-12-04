$TunnelToken = Read-Host "Enter Cloudflare Tunnel Token"

if ([string]::IsNullOrWhiteSpace($TunnelToken)) {
    Write-Host "Tunnel token is required." -ForegroundColor Red
    exit 1
}

if (-not (Get-Command cloudflared -ErrorAction SilentlyContinue)) {
    Write-Host "cloudflared is not installed." -ForegroundColor Red
    exit 1
}

try {
    cloudflared tunnel run --token $TunnelToken
}
finally {
    $TunnelToken = $null
}