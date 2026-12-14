param([string]$Root, [string]$Destination)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$base = (Get-Item -LiteralPath $Root).FullName.TrimEnd('\') + '\'
$temporary = "$Destination.tmp"
try {
    $zip = [IO.Compression.ZipFile]::Open($temporary, 'Create')
    try {
        Get-ChildItem -LiteralPath $base -File -Recurse | ForEach-Object {
            # Windows PowerShell Compress-Archive writes backslashes in ZIP paths.
            $entry = $_.FullName.Substring($base.Length).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $entry)
        }
    } finally {
        $zip.Dispose()
    }
    Move-Item -LiteralPath $temporary -Destination $Destination -Force
} finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
}
