$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Get-Content -Raw -LiteralPath (Join-Path $root 'src\XingyiStarry.ModelZoom\ModelZoomPlugin.cs')
$match = [regex]::Match($source, '\[BepInPlugin\(\s*"[^"]+"\s*,\s*"[^"]+"\s*,\s*"(\d+\.\d+\.\d+)"\s*\)\]')
if (-not $match.Success) { throw 'Could not determine the BepInPlugin version.' }
$version = $match.Groups[1].Value
[xml]$project = Get-Content -Raw -LiteralPath (Join-Path $root 'src\XingyiStarry.ModelZoom\XingyiStarry.ModelZoom.csproj')
if ($project.Project.PropertyGroup.Version -ne $version) { throw 'Project Version and BepInPlugin version differ.' }
return $version
