# From the repository root, validate both archives and run tests from a clean import.
$ErrorActionPreference='Stop'
$godot = "$PWD/.tools/godot/Godot_v4.7.2-stable_win64_console.exe"
$base = (Resolve-Path build/Outfitter).Path
$oldAppData = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
foreach($row in Get-Content -LiteralPath "$base/SHA256SUMS.txt") {
    $hash,$filename = $row -split '  ',2
    if ($filename -ne [IO.Path]::GetFileName($filename) -or (Get-FileHash -LiteralPath (Join-Path $base $filename)).Hash -ne $hash) {throw "Invalid build file $filename"}
    Write-Output "Verified $filename"
}
try {
$ErrorActionPreference='Stop'
$copy=Join-Path $PWD ("tmp/outfitter/verify-"+[guid]::NewGuid().ToString('N'))
$env:APPDATA = (New-Item -ItemType Directory -Path "$copy/appdata" -Force).FullName
$env:LOCALAPPDATA = (New-Item -ItemType Directory -Path "$copy/local" -Force).FullName
[IO.Compression.ZipFile]::ExtractToDirectory("$PWD/build/Outfitter/EXILE-0.15-Godot.zip",$copy)
Write-Output $copy
& $godot --headless --path "$copy/game" --import *> evidence/outfitter/fresh_import.txt
if($LASTEXITCODE -or (Select-String -Path evidence/outfitter/fresh_import.txt -Pattern '^(ERROR|SCRIPT ERROR)')){Get-Content evidence/outfitter/fresh_import.txt -Tail 14;throw "Import failed"}
& $godot --headless --path "$copy/game" --fixed-fps 60 --quit-after 1200 --script res://tests/production.gd *> evidence/outfitter/fresh_production.txt
Get-Content evidence/outfitter/fresh_production.txt -Tail 8
if ($LASTEXITCODE -or !(Select-String -Path evidence/outfitter/fresh_production.txt -Pattern 'PRODUCTION DONE 0') -or (Select-String -Path evidence/outfitter/fresh_production.txt -Pattern '^(ERROR|SCRIPT ERROR|FAIL)')){throw "Fresh source test failed"}
& $godot --headless --path "$copy/game" --fixed-fps 30 --quit-after 8500 --script res://tests/outfitter.gd *> evidence/outfitter/fresh_outfitter.txt
Get-Content evidence/outfitter/fresh_outfitter.txt -Tail 4
if ($LASTEXITCODE -or !(Select-String -Path evidence/outfitter/fresh_outfitter.txt -SimpleMatch 'OUTFITTER DONE 0') -or (Select-String -Path evidence/outfitter/fresh_outfitter.txt -Pattern '^(ERROR|SCRIPT ERROR|FAIL)')){throw "Fresh source equipment test failed"}
foreach($row in Get-Content -LiteralPath "evidence/outfitter/source_hashes.txt"){
    $hash,$name = $row -split '  ',2
    if((Get-FileHash -LiteralPath $name).Hash -ne $hash){throw "Source changed after build $name"}
    if((Get-FileHash -LiteralPath (Join-Path $copy $name)).Hash -ne $hash){throw "Source archive differs after import $name"}
}
Write-Output 'Verified exported input digests'
} finally {
    $env:APPDATA=$oldAppData
    $env:LOCALAPPDATA=$oldLocal
}
