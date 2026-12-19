param([switch]$SourceOnly)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build/Signal'
$proof = Join-Path $root 'evidence/signal'
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Write-ExilePackage([string]$ZipName, [string]$Base, [string[]]$Paths) {
    $target = Join-Path $build $ZipName
    $stream = [IO.FileStream]::new($target,[IO.FileMode]::Create)
    try {
        $zip = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($item in ($Paths | Sort-Object -Unique)) {
                $key = [IO.Path]::GetRelativePath($Base,$item).Replace('\','/')
                if ($key.StartsWith('..') -or $key.StartsWith('/')) {throw "Unexpected package path $key"}
                [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$item,$key,[IO.Compression.CompressionLevel]::Fastest)
            }
        } finally { $zip.Dispose() }
    } finally { $stream.Dispose() }
    $archive = [IO.Compression.ZipFile]::OpenRead($target)
    try {
        foreach ($entry in $archive.Entries) {
            $digest = [Security.Cryptography.SHA256]::Create()
            $inputStream = $entry.Open()
            try {
                $hash = [Convert]::ToHexString($digest.ComputeHash($inputStream))
                if ($hash -ne (Get-FileHash -LiteralPath (Join-Path $Base $entry.FullName)).Hash) {throw "Digest mismatch $($entry.FullName)"}
            } finally { $inputStream.Dispose(); $digest.Dispose() }
        }
        Write-Output "$ZipName verified $($archive.Entries.Count) files"
    } finally { $archive.Dispose() }
}
$source = @(foreach($dir in 'game','tools','licenses'){
    Get-ChildItem -LiteralPath (Join-Path $root $dir) -Recurse -File | Where-Object {
        $_.FullName -notmatch '\\(\.godot|__pycache__|\.git)\\' -and $_.Name -notmatch '(?i)credential|keystore|\.pfx$|\.tmp$'
    } | ForEach-Object FullName
})
$source += @("$root/docs/signal-cues.csv","$root/docs/signal.md","$root/docs/playing-signal.txt","$root/docs/link.md","$root/docs/playing-link.txt","$root/docs/harbor.md","$root/docs/playing-harbor.txt","$root/docs/clarity.md","$root/docs/playing-clarity.txt","$root/docs/threshold.md","$root/docs/playing-threshold.txt","$root/docs/strata.md","$root/docs/playing-strata.txt","$root/docs/foothold.md","$root/docs/playing-foothold.txt","$root/docs/outfitter.md","$root/docs/playing-outfitter.txt","$root/docs/crosswind.md","$root/docs/playing-crosswind.txt","$root/docs/homeward.md","$root/docs/playing-homeward.txt","$root/docs/breakline.md","$root/docs/playing-breakline.txt","$root/docs/tideway.md","$root/docs/playing-tideway.txt","$root/docs/interval.md","$root/docs/playing-interval.txt","$root/docs/lifeline.md","$root/docs/playing-lifeline.txt","$root/docs/resonance.md","$root/docs/playing-resonance.txt","$root/docs/afterlight.md","$root/docs/playing-afterlight.txt","$root/docs/quiet-line.md","$root/docs/playing-quiet-line.txt","$root/docs/campaign-assets.md","$root/docs/campaign-coverage.md","$root/docs/playing-zero-frontier.md","$root/docs/campaign-verification.md")
Write-ExilePackage "EXILE-0.22-Godot.zip" $root $source
if ($SourceOnly) {return}
Copy-Item -LiteralPath "$root/docs/playing-signal.txt" -Destination "$build/How to play.txt"
Write-ExilePackage "EXILE-0.22-Windows.zip" $build @("$build/EXILE.exe","$build/Godot.txt","$build/How to play.txt")
$files = @('EXILE.exe','EXILE-debug.exe','EXILE-debug.apk','EXILE-0.22-Windows.zip','EXILE-0.22-Godot.zip','Godot.txt','How to play.txt')
$sums = foreach ($file in $files){
    "$((Get-FileHash -LiteralPath (Join-Path $build $file)).Hash)  $file"
}
$sums | Set-Content "$build/SHA256SUMS.txt"
$sums | Set-Content "$proof/packages.txt"
