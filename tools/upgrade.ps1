# Upgrade a generated recovery save without reading the player's actual profiles.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$editor = "$root/.tools/godot/Godot_v4.7.2-stable_win64_console.exe"
$previous = "$root/build/Link/EXILE-0.21-Godot.zip"
if (!(Test-Path $previous)) { throw "This rehearsal requires the preserved 0.21 source package" }
$work = Join-Path $root ("tmp/signal/rehearsal-"+[guid]::NewGuid().ToString('N'))
$evidence = (New-Item -ItemType Directory -Force "$root/evidence/signal").FullName
$roaming = $env:APPDATA
$local = $env:LOCALAPPDATA
function Invoke-UpgradeStage([string]$Name,[string]$Project,[string[]]$Options,[string]$Expected){
    $log = Join-Path $evidence "$Name.txt"
    & $editor --headless --path $Project @Options *> $log
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern '^(ERROR|FAIL|SCRIPT ERROR)') -or ($Expected -and !(Select-String -Path $log -SimpleMatch $Expected))) {
        throw "Upgrade rehearsal failed at $Name. See $log"
    }
    Write-Output "$Name passed"
}
try {
    $env:APPDATA = (New-Item -ItemType Directory -Force "$work/appdata").FullName
    $env:LOCALAPPDATA = (New-Item -ItemType Directory -Force "$work/local").FullName
    [IO.Compression.ZipFile]::ExtractToDirectory($previous,"$work/previous")
    Invoke-UpgradeStage 'upgrade_old_import' "$work/previous/game" @('--import') ''
    Invoke-UpgradeStage 'upgrade_old' "$work/previous/game" @('--fixed-fps','60','--quit-after','3000','--script','res://tests/recovery.gd') 'RECOVERY DONE 0'
    $before = @(Get-ChildItem $env:APPDATA -Recurse -Filter '*.sav' | Where-Object DirectoryName -Like '*recovery_check' | Get-FileHash)
    if ($before.Count -eq 0) {throw "Missing generated saves"}
    Invoke-UpgradeStage 'upgrade' "$root/game" @('--fixed-fps','60','--quit-after','500','--script',"$root/tools/upgrade_check.gd") 'UPGRADE DONE 0'
    foreach($file in $before) {
        if ((Get-FileHash -LiteralPath $file.Path).Hash -ne $file.Hash) {throw "Prior checkpoint changed"}
    }
    "Matched $($before.Count) prior files" | Add-Content "$evidence/upgrade.txt"
} finally {
    $env:APPDATA = $roaming
    $env:LOCALAPPDATA = $local
}
