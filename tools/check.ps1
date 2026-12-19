$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$lock = Get-Content (Join-Path $PSScriptRoot 'toolchain.lock.json') -Raw | ConvertFrom-Json
foreach ($item in $lock.sha256.PSObject.Properties) {
    $file = Join-Path "$root/.tools" $item.Name
    $digest = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
    if ($digest -ne $item.Value) { throw "Mismatch for $file" }
    Write-Output "$file $digest"
}
$editor = "$root/.tools/godot/Godot_v4.7.2-stable_win64_console.exe"
if ((& $editor --version) -ne $lock.version) { throw 'Wrong Godot build' }
Write-Output $lock.version
git --version
