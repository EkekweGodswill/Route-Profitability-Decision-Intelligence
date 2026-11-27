<#
.SYNOPSIS
Sets or clears the developer-local Power Query file-path parameter.

.DESCRIPTION
Reads an ignored local.settings.json file and updates only pRawDataFilePath in
expressions.tmdl. Use -Reset before committing so the PBIP never stores a personal path.
#>

[CmdletBinding()]
param(
    [switch]$Reset,
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$SettingsPath
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($SettingsPath)) {
    $SettingsPath = Join-Path $ProjectRoot 'local.settings.json'
}

$expressionsPath = Join-Path $ProjectRoot 'Airline Revenue & Route Profitability.SemanticModel\definition\expressions.tmdl'
$content = [System.IO.File]::ReadAllText($expressionsPath)

if ($Reset) {
    $pathValue = ''
}
else {
    if (-not (Test-Path -LiteralPath $SettingsPath -PathType Leaf)) {
        throw "Local settings file not found: $SettingsPath. Copy local.settings.template.json to local.settings.json and set rawDataFilePath."
    }

    $settings = Get-Content -LiteralPath $SettingsPath -Raw | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace([string]$settings.rawDataFilePath)) {
        throw "rawDataFilePath is blank in $SettingsPath."
    }

    $resolved = Resolve-Path -LiteralPath $settings.rawDataFilePath -ErrorAction Stop
    if ((Get-Item -LiteralPath $resolved.Path).PSIsContainer) {
        throw "rawDataFilePath must point to the CSV file, not a directory: $($resolved.Path)"
    }

    $pathValue = $resolved.Path
}

$escapedPath = $pathValue.Replace('"', '""')
$updated = [regex]::Replace(
    $content,
    'expression pRawDataFilePath = "[^"]*" meta',
    ('expression pRawDataFilePath = "' + $escapedPath + '" meta'),
    1
)

if ($updated -eq $content) {
    throw 'pRawDataFilePath parameter declaration was not found or could not be updated.'
}

$encoding = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($expressionsPath, $updated, $encoding)
if ($Reset) {
    Write-Host 'Cleared pRawDataFilePath. The checked-in project is portable again.'
}
else {
    Write-Host "Configured pRawDataFilePath from ignored local settings: $pathValue"
}
