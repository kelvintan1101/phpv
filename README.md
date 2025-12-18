# phpv - PHP Version Switcher for Windows

A PowerShell-based PHP version switcher that auto-detects and switches PHP versions based on your project directory.

## Features

- **Auto-switch on `cd`** - Detects `.php_version` file and switches PHP automatically
- **Auto-switch on terminal open** - Works when opening PowerShell directly in a project folder
- **Manual switching** - Switch PHP version with a single command
- **Zero config** - Just drop PHP versions in `C:\tools\php\`

## Requirements

- Windows 10/11
- PowerShell 5.1+
- PHP versions installed in `C:\tools\php\<version>` (e.g., `C:\tools\php\7.4`, `C:\tools\php\8.2`)

## Installation

```powershell
# Clone or download to C:\phpv
cd C:\phpv

# Run installer (requires admin for PATH modification)
.\install.ps1
```

The installer will:
1. Add `C:\phpv` to your system PATH
2. Add an auto-switch hook to your PowerShell profile

## Usage

### Auto-Switch (Recommended)

Create a `.php_version` file in your project root:

```
8.2
```

Now PHP will auto-switch when you:
- `cd` into the project directory
- Open PowerShell/Terminal directly in that folder

### Quick Setup

```powershell
cd my-project
phpv --init 8.2    # Creates .php_version and switches PHP
```

### Commands

```powershell
phpv <version>       # Switch to PHP version (e.g., phpv 8.2)
phpv --list          # List available PHP versions
phpv --current       # Show current PHP version
phpv --init <ver>    # Create .php_version and switch
phpv --auto          # Auto-detect from .php_version
```

## Directory Structure

```
C:\tools\php\
├── 7.4\
│   └── php.exe
├── 8.1\
│   └── php.exe
└── 8.2\
    └── php.exe

C:\phpv\
├── phpv.ps1      # Main switcher script
├── install.ps1   # Installer
└── README.md
```

## How It Works

1. The installer adds a `Set-Location` override to your PowerShell profile
2. When you `cd` or open a terminal, it checks for `.php_version` in the current directory (and parents)
3. If found, it calls `phpv --auto` to update your PATH
4. PHP version is cached per-session to avoid redundant switches

## Troubleshooting

### PHP not switching?

1. Verify `.php_version` contains just the version number (e.g., `8.2`)
2. Ensure the version exists in `C:\tools\php\`
3. Restart your terminal after installation

### Reinstall the hook

```powershell
cd C:\phpv
.\install.ps1
```

The installer will automatically replace any outdated hook.

## License

MIT
