param(
    [string]$GameRoot = '',
    [ValidateSet('Release', 'Debug')][string]$Configuration = 'Release',
    [string]$GameReferencesTag = '',
    [string]$GitHubToken = ''
)
$ErrorActionPreference = 'Stop'
if ($GameRoot -and $GameReferencesTag) { throw 'Specify either -GameRoot or -GameReferencesTag, not both.' }
if (-not $GameRoot) {
    if (-not $GameReferencesTag) {
        $GameReferencesTag = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'game-references.json') | ConvertFrom-Json).tag
    }
    & (Join-Path $PSScriptRoot 'tools\Ensure-GameReferences.ps1') -Tag $GameReferencesTag -Token $GitHubToken
    $GameRoot = Join-Path $PSScriptRoot ".deps\game-references\$GameReferencesTag"
}
$gamePath = [IO.Path]::GetFullPath($GameRoot)
foreach ($process in Get-Process -Name AnnW -ErrorAction SilentlyContinue) {
    if ($process.Path -eq (Join-Path $gamePath 'AnnW.exe')) { throw 'Exit the target AnnW instance before building.' }
}
& (Join-Path $PSScriptRoot 'tools\Ensure-BepInEx.ps1')
& (Join-Path $PSScriptRoot 'tools\Test-GameReferences.ps1') -GameRoot $gamePath
$project = Join-Path $PSScriptRoot 'src\XingyiStarry.ModelZoom\XingyiStarry.ModelZoom.csproj'
& dotnet build $project -c $Configuration "-p:GameRoot=$gamePath" -p:UseSharedCompilation=false -p:NuGetAudit=false -p:DebugType=None -p:ContinuousIntegrationBuild=true
if ($LASTEXITCODE -ne 0) { throw 'Model Zoom build failed.' }
$destination = Join-Path $PSScriptRoot 'dist\BepInEx\plugins\XingyiStarry.ModelZoom'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "src\XingyiStarry.ModelZoom\bin\$Configuration\netstandard2.1\XingyiStarry.ModelZoom.dll") -Destination $destination -Force
Write-Host "Built: $destination"
