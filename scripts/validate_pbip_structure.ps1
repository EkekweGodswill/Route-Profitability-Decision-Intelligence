<#
.SYNOPSIS
Performs a read-only structural validation of the PBIP semantic-model and report definitions.

.DESCRIPTION
Checks table references, relationship endpoints, Power Query expression references,
and report field bindings without opening Power BI Desktop or modifying project files.
#>

[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$AllowLocalSourcePath
)

$ErrorActionPreference = 'Stop'

function ConvertTo-ModelName {
    param([Parameter(Mandatory)][string]$Name)

    $trimmed = $Name.Trim()
    if ($trimmed.Length -ge 2 -and $trimmed.StartsWith("'") -and $trimmed.EndsWith("'")) {
        return $trimmed.Substring(1, $trimmed.Length - 2).Replace("''", "'")
    }

    return $trimmed
}

function Add-ValidationError {
    param([Parameter(Mandatory)][string]$Message)

    $script:ValidationErrors.Add($Message)
}

function Test-FieldReference {
    param(
        [Parameter(Mandatory)]$Field,
        [Parameter(Mandatory)][hashtable]$Tables,
        [Parameter(Mandatory)][string]$File
    )

    if ($Field.PSObject.Properties.Name -contains 'Column') {
        $column = $Field.Column
        if ($null -eq $column -or $null -eq $column.Expression -or $null -eq $column.Expression.SourceRef) {
            return
        }
        $sourceRef = $column.Expression.SourceRef
        if (-not ($sourceRef.PSObject.Properties.Name -contains 'Entity')) {
            return
        }
        $entity = [string]$sourceRef.Entity
        $property = [string]$column.Property
        if ([string]::IsNullOrWhiteSpace($entity)) {
            return
        }
        if (-not $Tables.ContainsKey($entity)) {
            Add-ValidationError "${File}: unknown column table '$entity'."
        }
        elseif (-not $Tables[$entity].Columns.Contains($property)) {
            Add-ValidationError "${File}: unknown column '$entity[$property]'."
        }
    }

    if ($Field.PSObject.Properties.Name -contains 'Measure') {
        $measure = $Field.Measure
        if ($null -eq $measure -or $null -eq $measure.Expression -or $null -eq $measure.Expression.SourceRef) {
            return
        }
        $sourceRef = $measure.Expression.SourceRef
        if (-not ($sourceRef.PSObject.Properties.Name -contains 'Entity')) {
            return
        }
        $entity = [string]$sourceRef.Entity
        $property = [string]$measure.Property
        if ([string]::IsNullOrWhiteSpace($entity)) {
            return
        }
        if (-not $Tables.ContainsKey($entity)) {
            Add-ValidationError "${File}: unknown measure table '$entity'."
        }
        elseif (-not $Tables[$entity].Measures.Contains($property)) {
            Add-ValidationError "${File}: unknown measure '$entity[$property]'."
        }
    }
}

function Find-ReportReferences {
    param(
        [Parameter(Mandatory)]$Node,
        [Parameter(Mandatory)][hashtable]$Tables,
        [Parameter(Mandatory)][string]$File
    )

    if ($null -eq $Node -or $Node -is [string] -or $Node -is [ValueType]) {
        return
    }

    if ($Node -is [pscustomobject]) {
        if (($Node.PSObject.Properties.Name -contains 'Column') -or ($Node.PSObject.Properties.Name -contains 'Measure')) {
            Test-FieldReference -Field $Node -Tables $Tables -File $File
        }
        foreach ($property in @($Node.PSObject.Properties)) {
            Find-ReportReferences -Node $property.Value -Tables $Tables -File $File
        }
        return
    }

    if ($Node -is [System.Collections.IEnumerable]) {
        foreach ($item in $Node) {
            Find-ReportReferences -Node $item -Tables $Tables -File $File
        }
    }
}

$semanticRoot = Join-Path $ProjectRoot 'Airline Revenue & Route Profitability.SemanticModel\definition'
$reportRoot = Join-Path $ProjectRoot 'Airline Revenue & Route Profitability.Report\definition\pages'
$tableRoot = Join-Path $semanticRoot 'tables'
$ValidationErrors = [System.Collections.Generic.List[string]]::new()
$tables = @{}
$measureDefinitions = @{}

Get-ChildItem -LiteralPath $tableRoot -Filter '*.tmdl' | ForEach-Object {
    $content = Get-Content -LiteralPath $_.FullName -Raw
    $tableMatch = [regex]::Match($content, '(?m)^table\s+(.+?)\s*$')
    if (-not $tableMatch.Success) {
        Add-ValidationError "$($_.Name): no table declaration found."
        return
    }

    $tableName = ConvertTo-ModelName $tableMatch.Groups[1].Value
    $columns = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $measures = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
	$partitionCount = ([regex]::Matches($content, '(?m)^\tpartition\s+')).Count
	if ($partitionCount -eq 0) {
		Add-ValidationError "$($_.Name): every model table must declare at least one partition."
	}

    [regex]::Matches($content, '(?m)^\tcolumn\s+(.+?)(?:\s*=|\s*$)') | ForEach-Object {
        [void]$columns.Add((ConvertTo-ModelName $_.Groups[1].Value))
    }
    [regex]::Matches($content, '(?m)^\tmeasure\s+(.+?)(?:\s*=|\s*$)') | ForEach-Object {
        [void]$measures.Add((ConvertTo-ModelName $_.Groups[1].Value))
    }

	foreach ($measureName in $measures) {
		if ($measureDefinitions.ContainsKey($measureName)) {
			Add-ValidationError "Duplicate measure '$measureName' is declared in '$($_.Name)' and '$($measureDefinitions[$measureName])'."
		}
		else {
			$measureDefinitions[$measureName] = $_.Name
		}
	}

    $tables[$tableName] = [pscustomobject]@{
        Columns = $columns
        Measures = $measures
		PartitionCount = $partitionCount
        File = $_.FullName
    }
}

$modelContent = Get-Content -LiteralPath (Join-Path $semanticRoot 'model.tmdl') -Raw
[regex]::Matches($modelContent, '(?m)^ref table\s+(.+?)\s*$') | ForEach-Object {
    $tableName = ConvertTo-ModelName $_.Groups[1].Value
    if (-not $tables.ContainsKey($tableName)) {
        Add-ValidationError "model.tmdl: ref table '$tableName' has no matching table definition."
    }
}

$relationships = Get-Content -LiteralPath (Join-Path $semanticRoot 'relationships.tmdl') -Raw
foreach ($match in [regex]::Matches($relationships, '(?m)^\s*(fromColumn|toColumn):\s+(.+)$')) {
    $reference = $match.Groups[2].Value.Trim()
    $separator = $reference.LastIndexOf('.')
    if ($separator -lt 1) {
        Add-ValidationError "relationships.tmdl: invalid column reference '$reference'."
        continue
    }
    $tableName = ConvertTo-ModelName $reference.Substring(0, $separator)
    $columnName = ConvertTo-ModelName $reference.Substring($separator + 1)
    if (-not $tables.ContainsKey($tableName)) {
        Add-ValidationError "relationships.tmdl: unknown table '$tableName'."
    }
    elseif (-not $tables[$tableName].Columns.Contains($columnName)) {
        Add-ValidationError "relationships.tmdl: unknown column '$tableName[$columnName]'."
    }
}

$expressionContent = Get-Content -LiteralPath (Join-Path $semanticRoot 'expressions.tmdl') -Raw
$sourceParameter = [regex]::Match($expressionContent, '(?m)^expression pRawDataFilePath = "([^"]*)"')
if (-not $sourceParameter.Success) {
    Add-ValidationError "expressions.tmdl: pRawDataFilePath parameter declaration is missing."
}
elseif (-not [string]::IsNullOrWhiteSpace($sourceParameter.Groups[1].Value)) {
    if (-not $AllowLocalSourcePath) {
        Add-ValidationError "expressions.tmdl: pRawDataFilePath must be blank in the portable project definition. Use -AllowLocalSourcePath only for local refresh validation."
    }
}

if ($modelContent -notmatch '__PBI_TimeIntelligenceEnabled\s*=\s*0') {
    Add-ValidationError "model.tmdl: automatic date/time must be disabled for the production DimDate model."
}

$dimDateContent = Get-Content -LiteralPath (Join-Path $tableRoot 'DimDate.tmdl') -Raw
if ($dimDateContent -notmatch '(?m)^\s*dataCategory:\s*Time\s*$') {
    Add-ValidationError "DimDate.tmdl: DimDate must be tagged with dataCategory: Time."
}
$expressions = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
[regex]::Matches($expressionContent, '(?m)^expression\s+([A-Za-z0-9_]+)') | ForEach-Object {
    [void]$expressions.Add($_.Groups[1].Value)
}
foreach ($table in $tables.Values) {
    $content = Get-Content -LiteralPath $table.File -Raw
    foreach ($match in [regex]::Matches($content, '(?m)^\s*Source\s*=\s+([A-Za-z0-9_]+)\s*$')) {
        $expressionName = $match.Groups[1].Value
        if (-not $expressions.Contains($expressionName)) {
            Add-ValidationError "$($table.File): partition references unknown expression '$expressionName'."
        }
    }

    foreach ($match in [regex]::Matches($content, '\b([A-Za-z_][A-Za-z0-9_]*)\[([^\]]+)\]')) {
        $referencedTable = $match.Groups[1].Value
        $referencedObject = $match.Groups[2].Value
        if (-not $tables.ContainsKey($referencedTable)) {
            Add-ValidationError "$($table.File): DAX references unknown table '$referencedTable'."
        }
        elseif (-not $tables[$referencedTable].Columns.Contains($referencedObject) -and -not $tables[$referencedTable].Measures.Contains($referencedObject)) {
            Add-ValidationError "$($table.File): DAX references unknown object '$referencedTable[$referencedObject]'."
        }
    }
}

Get-ChildItem -LiteralPath $reportRoot -Recurse -Filter visual.json | ForEach-Object {
	$filePath = $_.FullName
    try {
		$visual = Get-Content -LiteralPath $filePath -Raw | ConvertFrom-Json
		Find-ReportReferences -Node $visual -Tables $tables -File $filePath
    }
    catch {
		Add-ValidationError "${filePath}: invalid JSON or unreadable visual definition. $($_.Exception.Message)"
    }
}

$legacyReportEntities = @('airline_route_profitability_cleaned', 'route_details', 'Dim_Date', 'Dim_Demand', 'Cost_Breakdown')
foreach ($entity in $legacyReportEntities) {
    $matches = rg -l -F $entity $reportRoot
    if ($LASTEXITCODE -eq 0 -and $matches) {
        Add-ValidationError "Report definitions still contain legacy entity name '$entity'."
    }
}

if ($ValidationErrors.Count -gt 0) {
    Write-Host "PBIP structural validation failed with $($ValidationErrors.Count) issue(s):" -ForegroundColor Red
    $ValidationErrors | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

Write-Host "PBIP structural validation passed." -ForegroundColor Green
Write-Host "Tables: $($tables.Count) | Expressions: $($expressions.Count) | Visual definitions: $((Get-ChildItem -LiteralPath $reportRoot -Recurse -Filter visual.json).Count)"
