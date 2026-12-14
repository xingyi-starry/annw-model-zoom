param([Parameter(Mandatory = $true)][string]$ArchivePath)
$ErrorActionPreference = 'Stop'
$expected = 'BepInEx/plugins/XingyiStarry.ModelZoom/XingyiStarry.ModelZoom.dll'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($ArchivePath)
$sha = [Security.Cryptography.SHA256]::Create()
try {
    if ($archive.Entries.Count -ne 1) { throw "Expected exactly one ZIP entry, found $($archive.Entries.Count)." }
    $entry = $archive.Entries[0]
    if ($entry.FullName -cne $expected -or -not $entry.Name) { throw "Unexpected ZIP entry: $($entry.FullName)" }
    $stream = $entry.Open()
    try {
        $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '').ToLowerInvariant()
        [pscustomobject]@{
            Archive = [IO.Path]::GetFullPath($ArchivePath)
            Path = $entry.FullName
            Size = $entry.Length
            SHA256 = $hash
        }
    } finally { $stream.Dispose() }
} finally {
    $sha.Dispose()
    $archive.Dispose()
}
