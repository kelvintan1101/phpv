# ==============================
# phpv - PHP Version Switcher for Windows
# Auto-detects PHP versions under C:\tools\php
# Supports per-project .php_version files
# ==============================

# --- Parse arguments manually ---
$version = $null
$list = $false
$auto = $false
$current = $false
$init = $false

for ($i = 0; $i -lt $args.Count; $i++) {
    $arg = $args[$i]
    switch -regex ($arg) {
        '^--?list$' { $list = $true }
        '^--?auto$' { $auto = $true }
        '^--?current$' { $current = $true }
        '^--?init$' { 
            $init = $true
            # Next arg is the version for init
            if ($i + 1 -lt $args.Count) {
                $version = $args[$i + 1]
                $i++
            }
        }
        default { if (-not $init) { $version = $arg } }
    }
}

# --- Configuration ---
$phpBase = "C:\tools\php"

if (-not (Test-Path $phpBase)) {
    Write-Error "PHP base folder not found: $phpBase"
    exit 1
}

# --- Detect installed PHP versions ---
$phpDirs = Get-ChildItem -Directory $phpBase | Where-Object {
    $_.Name -match '^\d+(\.\d+)?$'
}

$phpPaths = @{}
foreach ($dir in $phpDirs) {
    $v = $dir.Name
    $phpPaths[$v] = $dir.FullName
}

if ($phpPaths.Count -eq 0) {
    Write-Error "No PHP versions found in $phpBase"
    exit 1
}

# Default to highest version
$defaultVersion = ($phpPaths.Keys | Sort-Object {[version]$_} -Descending)[0]

# --- Functions ---
function Set-PHPVersion {
    param([string]$version)

    if (-not $phpPaths.ContainsKey($version)) {
        Write-Host "Available versions: $($phpPaths.Keys -join ', ')" -ForegroundColor Yellow
        throw "PHP version $version not found in $phpBase"
    }

    $phpPath = $phpPaths[$version]
    if (-not (Test-Path $phpPath)) {
        throw "Path '$phpPath' not found!"
    }

    # Remove old PHP paths and update PATH for the current user
    $oldPath = ($env:PATH -split ';') | Where-Object {$_ -notmatch 'C:\\tools\\php'}
    $newPath = "$phpPath;" + ($oldPath -join ';')

    # Persist to user PATH
    [Environment]::SetEnvironmentVariable('PATH', $newPath, [EnvironmentVariableTarget]::User)

    # Refresh current session PATH so php -v works immediately
    $env:PATH = $newPath

    Write-Host "Switched to PHP $version" -ForegroundColor Green
}

function Get-PhpVersionFromFile {
    param([string]$startDir)

    $dir = $startDir
    while ($dir -and $dir -ne [System.IO.Path]::GetPathRoot($dir)) {
        $phpFile = Join-Path $dir '.php_version'
        if (Test-Path $phpFile) {
            return (Get-Content $phpFile -Raw).Trim()
        }
        $dir = Split-Path $dir -Parent
    }
    return $null
}

# --- Main Logic ---
if ($list) {
    Write-Host "Available PHP versions in $phpBase" -ForegroundColor Cyan
    Write-Host ""
    foreach ($v in ($phpPaths.Keys | Sort-Object {[version]$_})) {
        Write-Host "  $v : $($phpPaths[$v])"
    }
    exit
}

if ($current) {
    $phpVersion = & php -v 2>$null | Select-Object -First 1
    if ($phpVersion) {
        Write-Host $phpVersion
    } else {
        Write-Host "PHP not found in PATH" -ForegroundColor Red
    }
    exit
}

if ($init) {
    if (-not $version) {
        Write-Host "Usage: phpv --init <version>" -ForegroundColor Yellow
        Write-Host "Example: phpv --init 8.2"
        exit 1
    }
    if (-not $phpPaths.ContainsKey($version)) {
        Write-Host "Version $version not found. Available: $($phpPaths.Keys -join ', ')" -ForegroundColor Red
        exit 1
    }
    Set-Content -Path ".php_version" -Value $version -NoNewline
    Write-Host "Created .php_version with version $version" -ForegroundColor Green
    Set-PHPVersion $version
    exit
}

if ($auto) {
    $currentDir = (Get-Location).Path
    $detectedVersion = Get-PhpVersionFromFile $currentDir

    if ($detectedVersion) {
        Set-PHPVersion $detectedVersion
    }
    exit
}

if ($version) {
    Set-PHPVersion $version
    exit
}

# No arguments - show usage
Write-Host "PHP Switcher" -ForegroundColor Cyan
Write-Host ""
Write-Host "Usage:"
Write-Host "  phpv <version>       Switch to PHP version (e.g., 8.2)"
Write-Host "  phpv --list          List available PHP versions"
Write-Host "  phpv --current       Show current PHP version"
Write-Host "  phpv --init <ver>    Create .php_version and switch"
Write-Host "  phpv --auto          Auto-detect from .php_version"
Write-Host ""
$phpVersion = & php -v 2>$null | Select-Object -First 1
if ($phpVersion) {
    Write-Host "Current: $phpVersion" -ForegroundColor Gray
}
