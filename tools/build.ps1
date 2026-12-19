# Build the offline campaign preview with the pinned portable tools.
param([switch]$Android,[switch]$ExportOnly,[switch]$TestOnly)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$game = Join-Path $root 'game'
$editor = Join-Path $root '.tools/godot/Godot_v4.7.2-stable_win64_console.exe'
$build = (New-Item -ItemType Directory -Force "$root/build/Signal").FullName
$proof = (New-Item -ItemType Directory -Force "$root/evidence/signal").FullName

function Invoke-ExileStep([string]$Name, [string[]]$Arguments) {
    $trace = Join-Path $proof "$Name.txt"
    & $editor --headless --path $game @Arguments *> $trace
    $result = $LASTEXITCODE
    $problems = Select-String -LiteralPath $trace -Pattern '^(SCRIPT ERROR|ERROR|FAIL)'
    if ($result -ne 0 -or $problems) {
        Get-Content -LiteralPath $trace -Tail 32
        throw "$Name failed. See $trace"
    }
    Write-Output "$Name passed (exit $result)"
}

& "$PSScriptRoot/check.ps1" > "$proof/inventory.txt"
Invoke-ExileStep 'import' @('--import')
if (-not $ExportOnly) {
foreach ($test in 'story','mission_test','controls','front_end','interruption','ascent','contacts','crossing') {
    Invoke-ExileStep $test @('--fixed-fps','60','--quit-after','4800','--script',"res://tests/$test.gd")
}
foreach ($test in 'rover','endurance','pilot','expedition','continuation','recovery','campaign_controls','production','frontier','afterlight','resonance','lifeline','interval','tideway','homeward','crosswind','outfitter','foothold','breakline','strata','threshold','clarity','link','signal') {
    $fps = if ($test -eq 'rover') {'60'} else {'30'}
    Invoke-ExileStep $test @('--fixed-fps',$fps,'--quit-after','60000','--script',"res://tests/$test.gd")
    if (-not (Select-String -LiteralPath "$proof/$test.txt" -SimpleMatch "$test DONE 0")) {
        throw "Incomplete $test test"
    }
}
if (-not (Select-String -LiteralPath "$proof/story.txt" -SimpleMatch "STORY DONE 0")) {
    throw "Incomplete story test"
}
foreach ($fps in '30','60','120') {
    Invoke-ExileStep "motor_$fps" @('--fixed-fps',$fps,'--script','res://tests/motor.gd')
    if (-not (Select-String -LiteralPath "$proof/motor_$fps.txt" -SimpleMatch 'MOTOR DONE failures 0')) {
        throw "Incomplete motor test at $fps fps"
    }
}
foreach ($name in 'ascent','interruption','contacts','crossing') {
    if (-not (Select-String -LiteralPath "$proof/$name.txt" -SimpleMatch "$name DONE")) {
        throw "Incomplete $name test"
    }
}
Invoke-ExileStep 'flight' @('--fixed-fps','30','--quit-after','3500','--script',"$root/tools/roof_mail.gd")
if (-not (Select-String -LiteralPath "$proof/flight.txt" -SimpleMatch 'ROOF DONE 0')) {
    throw 'Incomplete drone route'
}
Invoke-ExileStep 'faults' @('--script',"$root/tools/checkpoint_faults.gd")
if (-not (Select-String -LiteralPath "$proof/faults.txt" -SimpleMatch 'FAULTS DONE 0')) {
    throw 'Incomplete save corruption check'
}
Invoke-ExileStep 'route' @('--fixed-fps','30','--script','res://tests/run.gd')
if (-not (Select-String -LiteralPath "$proof/route.txt" -SimpleMatch 'Q02 DONE')) {
    throw 'Incomplete mission verification'
}

}
if ($TestOnly) { return }
Copy-Item -LiteralPath "$root/licenses/Godot.txt" -Destination "$build/Godot.txt"
Invoke-ExileStep 'windows_debug' @('--export-debug','Windows',"$build/EXILE-debug.exe")
Invoke-ExileStep 'windows' @('--export-release','Windows',"$build/EXILE.exe")
$targets = @("$build/EXILE.exe","$build/EXILE-debug.exe")
if ($Android) {
    Invoke-ExileStep 'android_build' @('--export-debug','Android',"$build/EXILE-debug.apk")
    $targets += "$build/EXILE-debug.apk"
}
Get-FileHash -LiteralPath $targets | ForEach-Object {
    "$($_.Hash)  $(Split-Path -Leaf $_.Path)"
} | Set-Content "$proof/build_hashes.txt"
Get-ChildItem -LiteralPath $game -Recurse -File | Where-Object FullName -NotMatch '\\\.godot\\' |
    Sort-Object FullName | ForEach-Object {
        "$((Get-FileHash -LiteralPath $_.FullName).Hash)  $([IO.Path]::GetRelativePath($root,$_.FullName))"
    } | Set-Content "$proof/source_hashes.txt"
Write-Output "Build ready in $build"
