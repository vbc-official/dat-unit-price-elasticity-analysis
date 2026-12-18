<#
.SYNOPSIS
PowerShell runner for standalone skill repository dat-unit-price-elasticity-analysis.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dat-unit-price-elasticity-analysis'
)

$ErrorActionPreference = 'Stop'
$SkillId = '214'
$SkillSlug = 'dat-unit-price-elasticity-analysis'
$RepoUrl = 'https://github.com/vbc-official/dat-unit-price-elasticity-analysis.git'

$RequiredInputs = @(
    @{ Field = 'Historical Sales & Price Log'; Detail = 'Weekly/daily SKU units_sold, realized_unit_price, list_price, and promo flags.' },
    @{ Field = 'Unit Cost (COGS)'; Detail = 'Variable unit cost and fulfillment cost per SKU to compute gross margin.' },
    @{ Field = 'Confounding Controls'; Detail = 'Inventory stockout flags, marketing spend, and holiday/seasonal indicators.' },
    @{ Field = 'Target SKUs or Categories'; Detail = 'Scope of products and candidate price change range (e.g., -10% to +15%).' }
)
$Checklist = @(
    'SKU-level elasticity table with point estimate, 95% confidence interval, and historical price range.',
    'Margin simulation table comparing current vs proposed prices on units, revenue, and gross profit.',
    'Diagnostic flags for low-variance or confounded SKUs.',
    'Recommended validation test design for top margin opportunities.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Estimating Price Elasticity and Margin Impact from Historical Sales'
            Category = 'Data Analytics & Spreadsheets'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
