# install.ps1 — Install woot-bot on Windows
# Run as Administrator: powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = "Stop"
$InstallDir = "C:\woot-auto"
$Repo = "minhnghia2k3/woot-auto-release"

# Get latest release tag
$Latest = (Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest").tag_name
Write-Host "Installing woot-bot $Latest..."

# Create install directory
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

# Download binary
$Url = "https://github.com/$Repo/releases/download/$Latest/woot-bot-windows.exe"
Invoke-WebRequest -Uri $Url -OutFile "$InstallDir\woot-bot.exe"
Write-Host "Downloaded woot-bot.exe to $InstallDir"

# Install Chrome if not present
$ChromePath = "C:\Program Files\Google\Chrome\Application\chrome.exe"
if (-not (Test-Path $ChromePath)) {
    Write-Host "Installing Chrome..."
    $ChromeUrl = "https://dl.google.com/chrome/install/latest/chrome_installer.exe"
    Invoke-WebRequest -Uri $ChromeUrl -OutFile "$env:TEMP\chrome_installer.exe"
    Start-Process "$env:TEMP\chrome_installer.exe" -Args "/silent /install" -Wait
    Remove-Item "$env:TEMP\chrome_installer.exe"
    Write-Host "Chrome installed."
} else {
    Write-Host "Chrome already installed."
}

# Create .env template if not exists
$EnvFile = "$InstallDir\.env"
if (-not (Test-Path $EnvFile)) {
    $EnvContent = @(
        "DISCORD_TOKEN=",
        "DISCORD_CHANNEL_ID=",
        "DISCORD_WEBHOOK=",
        "HEADLESS=false",
        "MAX_PARALLEL=10",
        "DB_PATH=woot.db"
    )
    $EnvContent | Out-File -FilePath $EnvFile -Encoding UTF8
    Write-Host "Created .env template at $EnvFile"
}

Write-Host ""
Write-Host "Done! To run:"
Write-Host "  cd $InstallDir"
Write-Host "  .\woot-bot.exe"
