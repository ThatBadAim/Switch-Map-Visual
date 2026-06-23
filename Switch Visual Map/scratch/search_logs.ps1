$logFile = 'C:\Users\admin\.gemini\antigravity\brain\2bf58ef3-f1a3-4dd6-bf08-6ab247c50063\.system_generated\logs\transcript.jsonl'
if (Test-Path $logFile) {
    $lines = Get-Content $logFile
    foreach ($line in $lines) {
        if ($line.Contains('"step_index":1101,') -or $line.Contains('"step_index":1102,')) {
            Write-Host "--- STEP ---"
            Write-Host $line
        }
    }
} else {
    Write-Host "Log file not found"
}
