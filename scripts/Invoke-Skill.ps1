<#
.SYNOPSIS
PowerShell runner for standalone skill repository web-micro-animations-motion.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/web-micro-animations-motion'
)

$ErrorActionPreference = 'Stop'
$SkillId = '009'
$SkillSlug = 'web-micro-animations-motion'
$RepoUrl = 'https://github.com/vbc-official/web-micro-animations-motion.git'

$RequiredInputs = @(
    @{ Field = 'Interaction Targets'; Detail = 'List of UI elements (drawers, cards, tabs, lists) and their trigger events (mount, unmount, hover, reorder).' },
    @{ Field = 'Animation Stack'; Detail = 'Pure CSS Transitions/Animations, View Transitions API, WAAPI, or Framer Motion / Motion.' },
    @{ Field = 'Performance Target'; Detail = 'Target frame rate (60fps/120fps) and lowest-spec target device class.' },
    @{ Field = 'Accessibility Policy'; Detail = 'Behavior required when `prefers-reduced-motion: reduce` is active.' }
)
$Checklist = @(
    'Centralized duration and easing tokens.',
    'Compositor-friendly micro-interaction implementations without `transition: all`.',
    'Verified `prefers-reduced-motion: reduce` behavior across all animated components.',
    'DevTools trace confirming 60fps frames and clean rapid-interrupt handling.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = '60fps UI Micro-Interactions and Reduced-Motion Transitions'
            Category = 'Frontend & Web Engineering'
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
