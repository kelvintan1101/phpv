Write-Host "Installing phpv..." -ForegroundColor Cyan

$installPath = "C:\phpv"

if (-not (Test-Path $installPath)) {
    Write-Error "phpv not found in $installPath! Please place phpv.ps1 here first."
    exit 1
}

# 1. Add phpv to PATH
$systemPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
if ($systemPath -notmatch [Regex]::Escape($installPath)) {
    Write-Host "Adding $installPath to system PATH..."
    $newPath = "$systemPath;$installPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, [EnvironmentVariableTarget]::Machine)
    Write-Host "[OK] Added phpv to PATH." -ForegroundColor Green
}
else {
    Write-Host "[OK] phpv already in PATH."
}

# 2. Add PowerShell Auto Switch Hook
$profileFile = $PROFILE

if (-not (Test-Path $profileFile)) {
    Write-Host "Creating PowerShell profile..."
    New-Item -ItemType File -Force -Path $profileFile | Out-Null
}

$hook = @'
# --- phpv Auto Switch Hook ---
function Invoke-PhpAutoSwitch {
    $versionFile = ".php_version"
    if (-not (Test-Path $versionFile)) {
        return
    }

    $desired = (Get-Content $versionFile -Raw).Trim()
    if (-not $desired) {
        return
    }

    # Cache current PHP version for this session
    if ($script:CurrentPhpVersion -eq $desired) {
        return
    }

    $result = & "C:\phpv\phpv.ps1" --auto
    if ($result) {
        Write-Host $result -ForegroundColor Cyan
    }

    $script:CurrentPhpVersion = $desired
}

function Set-Location {
    param([string]$path)
    Microsoft.PowerShell.Management\Set-Location $path
    Invoke-PhpAutoSwitch
}

# Run on profile load (handles "Open PowerShell here" or direct terminal open)
Invoke-PhpAutoSwitch

# Short alias for convenience
function phpv { & "C:\phpv\phpv.ps1" @args }
# --- End phpv Auto Switch Hook ---
'@



$profileContent = Get-Content $profileFile -Raw

# Remove old hooks (both old php_switch and new phpv)
$oldPattern = '(?s)# --- PHP Auto Switch Hook \(installed by php_switch\) ---.*?# --- End PHP Auto Switch Hook ---\r?\n?'
$newPattern = '(?s)# --- phpv Auto Switch Hook ---.*?# --- End phpv Auto Switch Hook ---\r?\n?'

if ($profileContent -match $oldPattern) {
    Write-Host "Removing old php_switch hook..."
    $profileContent = $profileContent -replace $oldPattern, ''
    Set-Content -Path $profileFile -Value $profileContent.TrimEnd()
    $profileContent = Get-Content $profileFile -Raw
}

if ($profileContent -match $newPattern) {
    Write-Host "Updating existing phpv hook..."
    $profileContent = $profileContent -replace $newPattern, ''
    Set-Content -Path $profileFile -Value $profileContent.TrimEnd()
}

Write-Host "Adding phpv hook to PowerShell profile..."
Add-Content -Path $profileFile -Value "`n$hook`n"
Write-Host "[OK] phpv hook added." -ForegroundColor Green

# 3. Reload profile
Write-Host "Reloading PowerShell profile..."
. $PROFILE

Write-Host ""
Write-Host "phpv installation complete!" -ForegroundColor Green
Write-Host "PHP base folder: C:\tools\php"
Write-Host ""
Write-Host "Commands:"
Write-Host "  phpv <version>       Switch PHP (e.g., phpv 8.2)"
Write-Host "  phpv --list          List available versions"
Write-Host "  phpv --current       Show current version"
Write-Host "  phpv --init <ver>    Create .php_version and switch"
Write-Host ""
