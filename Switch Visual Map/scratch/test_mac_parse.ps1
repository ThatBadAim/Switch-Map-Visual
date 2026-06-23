$macOutput = @"
Aging time is 300 sec

  Vlan        Mac Address         Port       Type
-------- --------------------- ---------- ----------
   1       d0:67:e5:ca:bb:8b       0         self

  2136     c8:b5:ad:c5:9a:f0    gi1/0/28   dynamic
"@

# C# regexes
$MacBaseRegex = [regex]"^\s*(?<vlan>\S+)\s+(?<mac>(?:[0-9a-fA-F]{2}[:\-]){5}[0-9a-fA-F]{2}|[0-9a-fA-F]{4}\.[0-9a-fA-F]{4}\.[0-9a-fA-F]{4}|[0-9a-fA-F]{12})"
$KnownMacTypes = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$KnownMacTypes.Add("dynamic") | Out-Null
$KnownMacTypes.Add("static") | Out-Null
$KnownMacTypes.Add("self") | Out-Null
$KnownMacTypes.Add("secure") | Out-Null
$KnownMacTypes.Add("system") | Out-Null
$KnownMacTypes.Add("learned") | Out-Null
$KnownMacTypes.Add("permanent") | Out-Null

function IsLikelyPortName($token) {
    if ([string]::IsNullOrEmpty($token)) { return $false }
    $t = $token.ToLowerInvariant()
    return $t.StartsWith("gi") -or
           $t.StartsWith("te") -or
           $t.StartsWith("fa") -or
           $t.StartsWith("po") -or
           $t.StartsWith("eth") -or
           $t.StartsWith("g") -or
           $t.StartsWith("e") -or
           [int]::TryParse($t, [ref]0)
}

$lines = $macOutput -split "\r?\n"
foreach ($line in $lines) {
    $trimmed = $line.Trim()
    if ([string]::IsNullOrEmpty($trimmed)) { continue }

    if ($MacBaseRegex.IsMatch($trimmed)) {
        $baseMatch = $MacBaseRegex.Match($trimmed)
        $vlan = $baseMatch.Groups["vlan"].Value.Trim()
        $rawMac = $baseMatch.Groups["mac"].Value.Trim()

        $rest = $trimmed.Substring($baseMatch.Length).Trim()
        $parts = $rest -split "\s+"

        $portName = ""
        if ($parts.Length -eq 1) {
            $portName = $parts[0]
        } elseif ($parts.Length -ge 2) {
            $part1 = $parts[0]
            $part2 = $parts[1]

            if ($KnownMacTypes.Contains($part2)) {
                $portName = $part1
            } elseif ($KnownMacTypes.Contains($part1)) {
                $portName = $part2
            } elseif (IsLikelyPortName($part1)) {
                $portName = $part1
            } else {
                $portName = $part1
            }
        }

        Write-Host "Matched Line: '$trimmed'"
        Write-Host "  VLAN: $vlan"
        Write-Host "  MAC: $rawMac"
        Write-Host "  Parsed Port Name: '$portName'"
    }
}
