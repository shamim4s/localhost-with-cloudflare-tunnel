# Localhost Web Server with Cloudflare Tunnel

Expose your local web application running at `http://localhost:3000`
to the internet using Cloudflare Tunnel.

This project supports temporary public URLs and permanent named tunnels.

---

## Table of Contents

1. Project Overview
2. Requirements
3. Install Cloudflared on Windows
4. Start Your Local Web Server
5. Method 1 - Quick Tunnel (No Account Required)
6. Method 2 - Named Cloudflare Tunnel
7. Cloudflare Account Setup
8. Create Cloudflare API Token
9. Configure Tunnel Token
10. Vite Configuration
11. PowerShell Automation
12. Troubleshooting
13. Security Guidelines
14. Useful Commands
15. Official Documentation

---

## 1. Project Overview

The purpose of this project is to expose a locally hosted web application
to the internet using Cloudflare Tunnel.

### Architecture

```text
Internet User
     |
     v
Cloudflare Network
     |
     v
Cloudflare Tunnel
     |
     v
Your Laptop (cloudflared)
     |
     v
http://localhost:3000
     |
     v
Local Web Application (Vite / React / Node.js)
```

### Local Application

| Setting | Value |
|---|---|
| Local URL | http://localhost:3000 |
| Local Port | 3000 |
| Tunnel Provider | Cloudflare |
| Tunnel Client | cloudflared |
| Operating System | Windows |
| Shell | PowerShell |
| Public URL | https://random.trycloudflare.com |

---

## 2. Requirements

Before starting, make sure you have:

- Windows 10 or Windows 11.
- PowerShell 5.1 or later.
- Internet connection.
- A local application running on port 3000.
- Cloudflare cloudflared client.

For Quick Tunnels, you do NOT need:

- Cloudflare account.
- Domain name.
- API Token.
- Tunnel Token.
- DNS configuration.

For Named Tunnels, you need a Cloudflare account and a domain
managed by Cloudflare to publish a custom hostname.

---

## 3. Install Cloudflared on Windows

Open PowerShell.

Run:

```powershell
winget install --id Cloudflare.cloudflared -e
```

Verify installation:

```powershell
cloudflared --version
```

If PowerShell cannot find cloudflared, restart PowerShell.

Official download:

https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/

---

## 4. Start Your Local Web Server

Start your application first.

For example:

```powershell
npm install
npm run dev -- --host 0.0.0.0 --port 3000
```

Check whether the application is responding:

```powershell
Invoke-WebRequest http://localhost:3000 -UseBasicParsing
```

If successful, your local web application is ready.

IMPORTANT:

Keep the local application running while using Cloudflare Tunnel.

---

## 5. Method 1 - Quick Tunnel (Recommended for Development)

Cloudflare Quick Tunnel creates a temporary public HTTPS URL.

Example:

```powershell
cloudflared tunnel --url http://localhost:3000
```

Cloudflare will generate a URL similar to:

```text
https://random-words.trycloudflare.com
```

Open this URL from another device or share it with someone.

### Quick Tunnel Features

- No Cloudflare account required.
- No domain purchase required.
- No API key required.
- No Tunnel Token required.
- Automatic HTTPS.
- Random public hostname.
- Temporary connection.
- No permanent DNS configuration.

### Important Limitations

- URL changes when a new tunnel is created.
- Tunnel stops when the cloudflared process stops.
- No uptime guarantee.
- Maximum 200 in-flight requests.
- Server-Sent Events (SSE) are not supported.
- Intended for development and testing.

Anyone with the public URL can access the application unless
additional access restrictions are configured.

### Optional Email Access Restriction

If your cloudflared version supports it, you can restrict access:

```powershell
cloudflared tunnel --url http://localhost:3000 --allowed-mail user@example.com
```

For multiple email addresses:

```powershell
cloudflared tunnel --url http://localhost:3000 `
    --allowed-mail user1@example.com `
    --allowed-mail user2@example.com
```

Visitors must verify their email using a one-time PIN.

---

## 6. Method 2 - Named Cloudflare Tunnel

Use a Named Tunnel when you need a persistent tunnel identity and
a custom hostname.

Requirements:

- Cloudflare account.
- Domain managed by Cloudflare.
- cloudflared installed on Windows.
- Tunnel Token.

### Benefits

- Stable tunnel identity.
- Custom domain.
- Persistent DNS configuration.
- Can run as a Windows service.
- Can be managed through Cloudflare Dashboard or API.

---

## 7. Cloudflare Account Setup

### Step 1: Create an Account

Visit:

https://dash.cloudflare.com/

Create an account or sign in.

### Step 2: Add Your Domain

1. Open Cloudflare Dashboard.
2. Select Add a Site.
3. Enter your domain.
4. Follow the DNS setup instructions.
5. Update nameservers with your domain registrar if requested.

A domain is required for a custom public hostname.

### Step 3: Create a Tunnel

Open:

https://one.dash.cloudflare.com/

Navigate to:

Networking > Tunnels

Then:

1. Click Create Tunnel.
2. Select Cloudflared.
3. Enter tunnel name: my-laptop-tunnel.
4. Click Save Tunnel.
5. Select Windows.
6. Select your architecture.
7. Copy the tunnel installation command.

### Step 4: Configure Public Hostname

Open your tunnel and configure a Published Application route.

Example:

| Setting | Value |
|---|---|
| Subdomain | app |
| Domain | yourdomain.com |
| Type | HTTP |
| Service | localhost:3000 |

Your public URL will be:

https://app.yourdomain.com

---

## 8. Create Cloudflare API Token (Optional)

An API Token is only necessary if you want to automate tunnel
creation, configuration, DNS management, or other account operations.

You do not need an API Token just to run a Quick Tunnel.

### API Token Creation

Visit:

https://dash.cloudflare.com/profile/api-tokens

1. Click Create Token.
2. Select a suitable custom token template.
3. Configure permissions.
4. Restrict the token to the necessary account and zone.
5. Create the token.
6. Copy it and store it securely.

### Recommended Permissions

For automated tunnel management:

| Resource | Permission |
|---|---|
| Account - Cloudflare Tunnel | Edit |
| Zone - DNS | Edit |

Depending on the API operation and available permission names,
Cloudflare also supports Cloudflare One Connectors Write or
Cloudflare One Connector: cloudflared Write.

Use the minimum permissions required.

### Important

Never use your Global API Key when an API Token will work.

Never commit API tokens to GitHub.

Never put API tokens in frontend JavaScript.

Never share API tokens publicly.

Use environment variables or a secure secrets manager.

---

## 9. Configure Tunnel Token

A remotely managed tunnel requires a Tunnel Token to run.

To get it:

1. Open Cloudflare Zero Trust Dashboard.
2. Navigate to Networking > Tunnels.
3. Select your tunnel.
4. Open Overview.
5. Locate Tunnel Token.
6. Reveal and copy the token.

The token commonly starts with:

```text
eyJ...
```

Run your tunnel:

```powershell
cloudflared tunnel run --token YOUR_TUNNEL_TOKEN
```

### Keep Tokens Secret

Do not commit tokens into source control.

For local testing, you can store a token in an environment variable:

```powershell
$env:TUNNEL_TOKEN = Read-Host "Enter Tunnel Token"

cloudflared tunnel run --token $env:TUNNEL_TOKEN

Remove-Item Env:TUNNEL_TOKEN
```

Anyone with the Tunnel Token can run that tunnel.

---

## 10. Vite Configuration

If your application uses Vite, you may receive this error:

```text
Blocked request. This host is not allowed.
```

This happens because Vite validates incoming hostnames.

Open:

```text
vite.config.js
```

Add:

```javascript
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    host: '0.0.0.0',
    port: 3000,
    allowedHosts: [
      '.trycloudflare.com'
    ],
  },
})
```

The leading dot permits subdomains of trycloudflare.com.

For a named tunnel, you can use an explicit hostname:

```javascript
allowedHosts: [
  'app.yourdomain.com'
]
```

Restart Vite after modifying the configuration.

```powershell
npm run dev
```

Security note:

Avoid `allowedHosts: true`. Only permit hostnames you trust.

---

## 11. PowerShell Automation

### A. Start Quick Tunnel

Save as:

start-tunnel.ps1

```powershell
$LocalUrl = "http://localhost:3000"

# Check local application
try {
    Invoke-WebRequest $LocalUrl -TimeoutSec 5 -UseBasicParsing |
        Out-Null
}
catch {
    Write-Host "Local application is not running!" -ForegroundColor Red
    exit 1
}

# Check cloudflared
if (-not (Get-Command cloudflared -ErrorAction SilentlyContinue)) {
    Write-Host "Installing cloudflared..."

    winget install --id Cloudflare.cloudflared -e

    Write-Host "Restart PowerShell and run this script again."
    exit
}

Write-Host "Starting Cloudflare Quick Tunnel..." -ForegroundColor Green

cloudflared tunnel --url $LocalUrl
```

### B. Start Named Tunnel

Save as:

start-named-tunnel.ps1

```powershell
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
```

### C. Run Scripts

Allow scripts in the current PowerShell session:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Start Quick Tunnel:

```powershell
.\start-tunnel.ps1
```

Start Named Tunnel:

```powershell
.\start-named-tunnel.ps1
```

Press CTRL+C to stop the tunnel.

---

## 12. Troubleshooting

### Problem 1: Local Application Not Running

Error:

```text
localhost:3000 is not responding
```

Solution:

Start your local application.

```powershell
npm run dev
```

Verify:

```powershell
curl.exe http://localhost:3000
```

### Problem 2: Vite Host Not Allowed

Error:

```text
Blocked request. This host is not allowed.
```

Solution:

Add your tunnel hostname to Vite server.allowedHosts.

For changing Quick Tunnel URLs:

```javascript
allowedHosts: ['.trycloudflare.com']
```

Restart Vite.

### Problem 3: Cloudflare HTTP 429

Error:

```text
quick tunnel provisioning failed with status 429
[10000] Tunnelstore request failed
```

Possible causes include:

- Temporary Cloudflare rate limiting.
- Too many tunnel creation attempts.
- Cloudflare-side service restrictions.
- Temporary network or service problems.

Solution:

1. Stop old cloudflared processes.
2. Wait before retrying.
3. Check Cloudflare service status.
4. Try again with a single tunnel process.
5. If the problem persists, use a Named Tunnel.

Check processes:

```powershell
Get-Process cloudflared -ErrorAction SilentlyContinue
```

Stop old processes if necessary:

```powershell
Get-Process cloudflared -ErrorAction SilentlyContinue |
    Stop-Process -Force
```

Check Cloudflare status:

https://www.cloudflarestatus.com/

Note:

HTTP 429 from Quick Tunnel provisioning is different from the
200 in-flight request limit of an established Quick Tunnel.

### Problem 4: Tunnel Connection Failed

Check your installation:

```powershell
cloudflared --version
```

Check network connectivity:

```powershell
Test-NetConnection 1.1.1.1 -Port 443
```

Cloudflare Tunnel generally requires outbound connectivity
to Cloudflare, including port 7844 for tunnel connections.

### Problem 5: Public URL Does Not Open

Verify:

1. Your local application is running.
2. cloudflared is still running.
3. The correct public URL is being used.
4. Vite allows the public hostname.
5. Your application does not require an unavailable local resource.

---

## 13. Security Guidelines

Cloudflare Tunnel does not automatically make your application
private.

Anyone who knows your public URL may access it unless you
configure authentication or other restrictions.

Recommended precautions:

- Do not expose admin dashboards publicly without authentication.
- Do not expose databases directly.
- Do not publish environment files or API secrets.
- Enable Cloudflare Access for sensitive applications.
- Restrict Quick Tunnel visitors by email when supported.
- Keep cloudflared updated.
- Never publish Tunnel Tokens or API Tokens.
- Use HTTPS for public traffic.
- Avoid using development servers for production.

---

## 14. Useful Commands

| Purpose | Command |
|---|---|
| Check version | cloudflared --version |
| Start Quick Tunnel | cloudflared tunnel --url http://localhost:3000 |
| Start Named Tunnel | cloudflared tunnel run --token TOKEN |
| Check local server | curl.exe http://localhost:3000 |
| Check process | Get-Process cloudflared |
| Stop process | Stop-Process -Name cloudflared |
| Check port | Test-NetConnection localhost -Port 3000 |

---

## 15. Official Documentation

Cloudflare Quick Tunnels:

https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/

Cloudflare Tunnel Setup:

https://developers.cloudflare.com/tunnel/get-started/

Cloudflare Tunnel Tokens:

https://developers.cloudflare.com/tunnel/reference/tunnel-tokens/

Cloudflare Tunnel Permissions:

https://developers.cloudflare.com/tunnel/features/locally-managed-tunnels/tunnel-permissions/

Cloudflare API:

https://developers.cloudflare.com/api/

Cloudflare Dashboard:

https://dash.cloudflare.com/

Cloudflare Zero Trust:

https://one.dash.cloudflare.com/

Cloudflare Status:

https://www.cloudflarestatus.com/

Vite Configuration:

https://vite.dev/config/server-options

---

## Project Summary

This project allows a local web server running on port 3000
to be shared securely through Cloudflare Tunnel.

For development and quick demonstrations, use Quick Tunnel.

For stable hostnames and longer-term deployment, use Named Tunnel
with a Cloudflare account and a domain.

Remember: Your laptop and local application must remain running
while the tunnel is active.

---

Generated README for Localhost Cloudflare Tunnel Project.
