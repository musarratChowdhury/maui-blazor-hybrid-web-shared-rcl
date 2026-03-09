<#
.SYNOPSIS
    Packages the published MAUI app into a zip and places it in the releases folder.

.DESCRIPTION
    - Reads version from MyApp.Maui/appsettings.json
    - Zips all files from the publish output folder
    - Saves to MyApp.Maui/releases/Release-{version}.zip

.EXAMPLE
    .\Pack-Release.ps1
#>

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$MauiProjectRoot = $ScriptDir
$AppSettingsPath = Join-Path $MauiProjectRoot "appsettings.json"
$PublishPath = Join-Path $MauiProjectRoot "bin\Release\net10.0-windows10.0.19041.0\win-x64\publish"
$ReleasesPath = Join-Path $MauiProjectRoot "releases"

# Resolve version from appsettings.json
$Version = "1.0.0"
if (Test-Path $AppSettingsPath) {
    try {
        $Config = Get-Content $AppSettingsPath -Raw | ConvertFrom-Json
        if ($Config.Version) {
            $Version = $Config.Version -replace '[^\d\.]', ''
            if ([string]::IsNullOrWhiteSpace($Version)) { $Version = "1.0.0" }
        }
    }
    catch {
        Write-Warning "Could not parse appsettings.json, using default version 1.0.0"
    }
}

# Ensure publish folder exists
if (-not (Test-Path $PublishPath)) {
    Write-Error "Publish folder not found: $PublishPath. Run 'dotnet publish' first."
}

# Create releases folder
if (-not (Test-Path $ReleasesPath)) {
    New-Item -ItemType Directory -Path $ReleasesPath -Force | Out-Null
}

$ZipFileName = "Release-$Version.zip"
$ZipFilePath = Join-Path $ReleasesPath $ZipFileName

# Remove existing zip if present
if (Test-Path $ZipFilePath) {
    Remove-Item $ZipFilePath -Force
}

Write-Host "Packaging publish output to $ZipFileName (version: $Version)..."

# Zip contents of publish folder (files at root of zip, no nested "publish" folder)
$PublishContents = Join-Path $PublishPath "*"
$TempZip = Join-Path $env:TEMP "maui-release-$([guid]::NewGuid().ToString('N').Substring(0,8)).zip"

try {
    Compress-Archive -Path $PublishContents -DestinationPath $TempZip -Force
    Move-Item -Path $TempZip -Destination $ZipFilePath -Force
}
catch {
    if (Test-Path $TempZip) { Remove-Item $TempZip -Force -ErrorAction SilentlyContinue }
    throw
}

$SizeMB = [math]::Round((Get-Item $ZipFilePath).Length / 1MB, 2)
Write-Host "Done. Output: $ZipFilePath ($SizeMB MB)"
