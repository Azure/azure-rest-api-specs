function ConvertTo-ApiVersionSet($Entries) {
    if ($Entries -isnot [array]) {
        return $null
    }
    $values = [System.Collections.Generic.SortedDictionary[string, object]]::new([StringComparer]::Ordinal)
    foreach ($entry in $Entries) {
        if ($entry -isnot [System.Collections.IDictionary] -or
            $entry['version'] -isnot [string] -or [string]::IsNullOrWhiteSpace($entry['version']) -or
            ($null -ne $entry['namespace'] -and $entry['namespace'] -isnot [string])) {
            return $null
        }
        $normalized = [ordered]@{ namespace = [string]$entry['namespace']; version = $entry['version'] }
        $key = ConvertTo-Json -InputObject $normalized -Compress
        $values[$key] = $normalized
    }
    return @($values.Values)
}

function Format-ApiVersionMismatch([string]$Expected, $Entries) {
    $groups = [System.Collections.Generic.SortedDictionary[string, object]]::new([StringComparer]::Ordinal)
    foreach ($entry in $Entries) {
        $namespace = $entry['namespace']
        if (-not $groups.ContainsKey($namespace)) {
            $groups[$namespace] = [System.Collections.Generic.List[string]]::new()
        }
        $groups[$namespace].Add($entry['version'])
    }
    $rows = foreach ($namespace in $groups.Keys) {
        $versions = $groups[$namespace]
        if (@($versions | Where-Object { -not [string]::Equals($_, $Expected, [StringComparison]::OrdinalIgnoreCase) }).Count -eq 0) {
            continue
        }
        $label = if ($namespace) { Format-CodeSpan $namespace } else { 'Namespace not reported' }
        "| $label | $(($versions | ForEach-Object { Format-CodeSpan $_ }) -join '<br>') |"
    }
    if (-not $rows) {
        return ''
    }
    @(
        '<!-- azsdk-api-version-warning:v1:start -->'
        '> [!WARNING]'
        '> **Generated API versions do not match the release plan.**'
        '>'
        "> The release plan API version is $(Format-CodeSpan $Expected). If the generated API versions are unintended, create a spec PR that sets the intended API version in ``tspconfig.yaml``; merging that PR will trigger SDK regeneration. If the release plan is outdated, update its API version."
        ''
        '| Namespace | Generated API Versions |'
        '| :--- | :--- |'
        $rows
        '<!-- azsdk-api-version-warning:v1:end -->'
    ) -join "`n"
}

function New-ApiVersionComparison($Entries, [bool]$Complete, $ReleasePlanApiVersion) {
    $skipped = @{ header = ''; hasChanges = $false; labelAction = 'none' }
    # Release plans for multi-version projects leave the API version empty, so there is no baseline.
    if ($ReleasePlanApiVersion -isnot [string] -or [string]::IsNullOrWhiteSpace($ReleasePlanApiVersion)) {
        return $skipped
    }
    $current = if ($Complete) { ConvertTo-ApiVersionSet $Entries } else { $null }
    if ($null -eq $current -or $current.Count -eq 0) {
        Write-MetadataWarning 'API version comparison skipped: complete generated API version metadata is unavailable.'
        return $skipped
    }
    $warning = Format-ApiVersionMismatch $ReleasePlanApiVersion.Trim() $current
    return @{
        header = $(if ($warning) { "$warning`n" } else { '' })
        hasChanges = [bool]$warning
        labelAction = $(if ($warning) { 'add' } else { 'remove' })
    }
}
