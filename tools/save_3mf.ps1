<#
.SYNOPSIS
  Gespeichertes PrusaSlicer-Projekt (.3mf) mit Datums-Praefix in einen
  Zielordner kopieren:  YYYY-MM-DD-<name>.3mf

  Windows-Version von save_3mf.lua, laeuft ohne Lua-Interpreter.
  KEIN PrusaSlicer-Plugin: die Lua-Plugins im Slicer laufen in einer
  Sandbox ohne Dateizugriff und koennen das offene Projekt nicht speichern.
  Ablauf: erst im Slicer "Save Project as", dann dieses Skript.

  Config (.env, Vorlage tools/.env.example) liegt NICHT im Repo, sondern in
  $env:APPDATA\prusaslicer-lua\.env mit SAVE_3MF_FOLDER=...
  Reihenfolge: -Folder > $env:SAVE_3MF_FOLDER > .env > $env:OneDrive\3dp

.EXAMPLE
  .\tools\save_3mf.ps1 "C:\pfad\zum\projekt.3mf"
  .\tools\save_3mf.ps1 "C:\pfad\projekt.3mf" -Folder "D:\anderer\ordner"
  .\tools\save_3mf.ps1 "C:\pfad\projekt.3mf" -Name "haken-v10"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Source,

    # Default: $env:OneDrive\3dp (kein hartcodierter Benutzerpfad)
    [string]$Folder,

    [string]$Name,

    # Default: $env:APPDATA\prusaslicer-lua\.env
    [string]$EnvFile
)

$ErrorActionPreference = 'Stop'

function Expand-EnvVars([string]$Value, [string]$Where) {
    $expand = {
        param($m)
        $name = $m.Groups[1].Value
        $v = [Environment]::GetEnvironmentVariable($name)
        if ($null -eq $v) {
            throw "Environment variable not set: $name (in $Where)"
        }
        $v
    }
    $Value = [regex]::Replace($Value, '\$env:([A-Za-z_][A-Za-z0-9_]*)', $expand)
    $Value = [regex]::Replace($Value, '\$\{([A-Za-z_][A-Za-z0-9_]*)\}', $expand)
    $Value = [regex]::Replace($Value, '%([A-Za-z_][A-Za-z0-9_]*)%', $expand)
    $Value
}

function Read-EnvValue([string]$Path, [string]$Key) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $null
    }
    $found = $null
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$') {
            if ($Matches[1] -eq $Key) {
                $found = $Matches[2] -replace '^"(.*)"$', '$1' -replace "^'(.*)'$", '$1'
            }
        }
    }
    if (-not $found) { return $null }
    Expand-EnvVars $found $Path
}

# Reihenfolge: -Folder > $env:SAVE_3MF_FOLDER > .env > $env:OneDrive\3dp
if (-not $Folder -and $env:SAVE_3MF_FOLDER) {
    $Folder = Expand-EnvVars $env:SAVE_3MF_FOLDER 'SAVE_3MF_FOLDER'
}
if (-not $Folder) {
    if (-not $EnvFile -and $env:APPDATA) {
        $EnvFile = Join-Path $env:APPDATA 'prusaslicer-lua\.env'
    }
    $Folder = Read-EnvValue $EnvFile 'SAVE_3MF_FOLDER'
}
if (-not $Folder) {
    if (-not $env:OneDrive) {
        throw 'No -Folder given, no SAVE_3MF_FOLDER in config, and $env:OneDrive is not set.'
    }
    $Folder = Join-Path $env:OneDrive '3dp'
}

if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
    throw "Source not found: $Source"
}
if ([IO.Path]::GetExtension($Source) -ine '.3mf') {
    throw "Source is not a .3mf file: $Source"
}

$base = if ($Name) { $Name } else { [IO.Path]::GetFileNameWithoutExtension($Source) }
$base = $base -replace '^\d{4}-\d{2}-\d{2}[-_ ]*', ''
$base = $base -replace '[<>:"/\\|?*]', '-'
$base = $base.Trim('-', '_', ' ', '.')
if (-not $base) { $base = 'projekt' }

$stem = '{0}-{1}' -f (Get-Date -Format 'yyyy-MM-dd'), $base

New-Item -ItemType Directory -Path $Folder -Force | Out-Null

# Nie ueberschreiben: existiert das Ziel schon, kommt -2, -3, ... dran.
$target = Join-Path $Folder "$stem.3mf"
$counter = 1
while (Test-Path -LiteralPath $target) {
    $counter++
    $target = Join-Path $Folder "$stem-$counter.3mf"
}

Copy-Item -LiteralPath $Source -Destination $target
$bytes = (Get-Item -LiteralPath $target).Length
if ($bytes -eq 0) {
    Remove-Item -LiteralPath $target
    throw "Source is empty, nothing copied: $Source"
}

"$target  ($bytes bytes)"
