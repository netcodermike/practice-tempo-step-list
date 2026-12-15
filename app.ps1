param([Parameter(Mandatory, Position=0)][string]$InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Get-WholeNumber($Document, [string]$Key, [int]$Min, [int]$Max) {
    $value = $Document[$Key]
    if (($value -isnot [long] -and $value -isnot [int]) -or $value -lt $Min -or $value -gt $Max) {
        throw "$Key must be an integer from $Min to $Max."
    }
    return [int]$value
}

function Get-Report($Document) {
    $start = Get-WholeNumber $Document 'startBpm' 20 300
    $goal = Get-WholeNumber $Document 'goalBpm' 20 300
    $step = Get-WholeNumber $Document 'stepBpm' 1 100
    $repeats = Get-WholeNumber $Document 'repetitions' 1 50
    $seconds = Get-WholeNumber $Document 'secondsPerRepetition' 1 600
    $rest = if ($Document.Contains('restSeconds')) { Get-WholeNumber $Document 'restSeconds' 0 120 } else { 0 }
    $direction = [Math]::Sign($goal - $start)
    $stages = [System.Collections.Generic.List[object]]::new()
    $current = $start
    $time = 0
    $playTime = $repeats * $seconds
    while ($true) {
        $restAfter = if ($current -eq $goal) { 0 } else { $rest }
        $stages.Add([ordered]@{ bpm = $current; beginSeconds = $time; repetitions = $repeats
            workSeconds = $playTime; restAfterSeconds = $restAfter
            endWorkSeconds = $time + $playTime })
        $time += $playTime + $restAfter
        if ($current -eq $goal) { break }
        $current += $direction * [Math]::Min($step, [Math]::Abs($goal - $current))
    }
    $activeTime = $stages.Count * $playTime
    return [ordered]@{ stageCount = $stages.Count; totalSeconds = $time
        activeSeconds = $activeTime; restSecondsTotal = $time - $activeTime
        secondsPerRepetition = $seconds; stages = $stages.ToArray() }
}

try {
    $document = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable -NoEnumerate -DateKind String
    if ($document -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object.' }
    Get-Report $document | ConvertTo-Json -Depth 16 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
