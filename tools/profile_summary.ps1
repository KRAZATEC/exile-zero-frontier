# Run from the workspace after the desktop profiling script.
$ErrorActionPreference = 'Stop'
function Get-ExilePerformance([string]$File) {
 $sample = @(Import-Csv -LiteralPath $File)
 if($sample.Count -ne 2160){throw "Incomplete profile"}
 foreach($key in @("All") + @($sample.scene|Sort-Object -Unique)) {
 $s = if($key -eq "All"){ $sample } else { @($sample | Where-Object scene -EQ $key) }
 $ordered = @($s | ForEach-Object {[double]$_.elapsed_ms} | Sort-Object)
 $p = ($ordered | Where-Object {$_ -le (1000/60+1)}).Count
 [PSCustomObject]@{ Scene=$key; Frames=$ordered.Count; Median=$ordered[$ordered.Count/2-1]; P95=$ordered[[Math]::Ceiling(.95*$ordered.Count)-1]; P99=$ordered[[Math]::Ceiling(.99*$ordered.Count)-1]; Worst=$ordered[-1]; Draws=($s.draws|ForEach-Object {[int]$_}|Measure-Object -Maximum).Maximum; Percent=[math]::Round(100*$p/$ordered.Count,2) }
 }
}
foreach($folder in 'evidence/resonance/baseline','evidence/resonance'){
 if (!(Test-Path -LiteralPath "$folder/frames.csv")) {continue}
 $report = Get-ExilePerformance "$folder/frames.csv"
 $report | Export-Csv "$folder/summary.csv"
 $report |Format-Table | Out-String |Write-Output
}
