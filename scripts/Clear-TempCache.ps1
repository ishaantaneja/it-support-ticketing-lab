# Requires PowerShell 5.1 or later.
# Removes files from user temp folders and, with -WindowsTemp, from
# C:\Windows\Temp when the session is elevated. Locked files are skipped.
# Use -WhatIf to see what would be removed without deleting anything.

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "Medium")]
param(
    [Parameter(Mandatory = $false)]
    [switch]$WindowsTemp
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

$targets = New-Object System.Collections.Generic.List[string]
foreach ($candidate in @($env:TEMP, $env:TMP)) {
    if (-not [string]::IsNullOrWhiteSpace($candidate) -and (Test-Path -Path $candidate)) {
        $resolved = (Resolve-Path -Path $candidate).Path
        if (-not $targets.Contains($resolved)) {
            $targets.Add($resolved)
        }
    }
}
if ($WindowsTemp) {
    if (-not (Test-IsAdministrator)) {
        Write-Warning "Skipping C:\Windows\Temp because this session is not elevated."
    }
    elseif (Test-Path -Path "C:\Windows\Temp") {
        $resolved = (Resolve-Path -Path "C:\Windows\Temp").Path
        if (-not $targets.Contains($resolved)) {
            $targets.Add($resolved)
        }
    }
}

$removed = 0
$bytes = [int64]0
$skipped = 0

foreach ($folder in $targets) {
    Write-Host "Cleaning $folder"
    $items = Get-ChildItem -Path $folder -Force -Recurse -ErrorAction SilentlyContinue
    if (-not $items) {
        continue
    }
    # Remove files first, then empty directories.
    $files = $items | Where-Object { -not $_.PSIsContainer }
    foreach ($file in $files) {
        $size = 0
        try {
            $size = [int64]$file.Length
        }
        catch {
            $size = 0
        }
        if ($PSCmdlet.ShouldProcess($file.FullName, "Remove temp file")) {
            try {
                Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
                $removed++
                $bytes += $size
            }
            catch {
                $skipped++
            }
        }
    }
    $dirs = $items | Where-Object { $_.PSIsContainer } | Sort-Object { $_.FullName.Length } -Descending
    foreach ($dir in $dirs) {
        if ($PSCmdlet.ShouldProcess($dir.FullName, "Remove empty temp directory")) {
            try {
                Remove-Item -LiteralPath $dir.FullName -Force -ErrorAction Stop
            }
            catch {
                $skipped++
            }
        }
    }
}

$freedMb = [math]::Round($bytes / 1MB, 2)
Write-Host "Removed $removed file(s), about $freedMb MB. Skipped $skipped locked or in-use item(s)."
