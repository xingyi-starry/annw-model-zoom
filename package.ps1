param(
    [string]$GameRoot = '',
    [string]$GameReferencesTag = '',
    [string]$GitHubToken = '',
    [string]$OutputDirectory = (Join-Path $PSScriptRoot 'releases')
)
$ErrorActionPreference = 'Stop'
$version = & (Join-Path $PSScriptRoot 'tools\Get-PluginVersion.ps1')
$buildArguments = @{
    Configuration = 'Release'
    GameRoot = $GameRoot
    GameReferencesTag = $GameReferencesTag
    GitHubToken = $GitHubToken
}
& (Join-Path $PSScriptRoot 'build.ps1') @buildArguments
$payload = Join-Path $PSScriptRoot 'dist\BepInEx\plugins\XingyiStarry.ModelZoom\XingyiStarry.ModelZoom.dll'
$item = Get-Item -LiteralPath $payload
if ($item.VersionInfo.FileVersion -ne "$version.0" -or $item.VersionInfo.ProductVersion -ne $version) {
    throw "Assembly version does not match plugin version $version."
}
$outputRoot = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null
$archivePath = Join-Path $outputRoot "XingyiStarry-Model-Zoom-$version-annw.zip"
$entryName = 'BepInEx/plugins/XingyiStarry.ModelZoom/XingyiStarry.ModelZoom.dll'
Add-Type -AssemblyName System.IO.Compression
$fileStream = [IO.File]::Open($archivePath, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
try {
    $archive = [IO.Compression.ZipArchive]::new($fileStream, [IO.Compression.ZipArchiveMode]::Create, $false)
    try {
        $entry = $archive.CreateEntry($entryName, [IO.Compression.CompressionLevel]::Optimal)
        $entry.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
        $input = [IO.File]::OpenRead($payload)
        try {
            $output = $entry.Open()
            try { $input.CopyTo($output) } finally { $output.Dispose() }
        } finally { $input.Dispose() }
    } finally { $archive.Dispose() }
} finally { $fileStream.Dispose() }
& (Join-Path $PSScriptRoot 'tools\Test-ReleasePackage.ps1') -ArchivePath $archivePath
$archiveHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
"$archiveHash  $(Split-Path -Leaf $archivePath)" | Set-Content -LiteralPath (Join-Path $outputRoot 'SHA256SUMS.txt') -Encoding ascii
Write-Host "Package ready: $archivePath"
