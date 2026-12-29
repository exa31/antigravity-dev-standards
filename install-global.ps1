[CmdletBinding()]
param(
    [switch]$Copy,
    [switch]$IncludeHooks
)

$ErrorActionPreference = 'Stop'

$repoRoot = $PSScriptRoot
$sourceSkillsRoot = Join-Path $repoRoot 'skills'
$sourceHooksRoot = Join-Path $repoRoot 'hooks'
$configRoot = Join-Path $env:USERPROFILE '.gemini\config'
$pluginsRoot = Join-Path $configRoot 'plugins'
$targetSkillsRoot = Join-Path $configRoot 'skills'
$pluginDir = Join-Path $pluginsRoot 'dev-standards'

if (-not (Test-Path (Join-Path $repoRoot 'plugin.json'))) {
    throw "plugin.json not found in $repoRoot"
}

New-Item -ItemType Directory -Force -Path $pluginsRoot | Out-Null

# Clean up old loose copies of OUR 7 skills only (never touches unrelated user skills)
if (Test-Path $sourceSkillsRoot) {
    $ourSkills = @(Get-ChildItem -Path $sourceSkillsRoot -Directory | Select-Object -ExpandProperty Name)
    foreach ($skillName in $ourSkills) {
        $looseSkillDir = Join-Path $targetSkillsRoot $skillName
        if (Test-Path $looseSkillDir) {
            Remove-Item -Recurse -Force $looseSkillDir
            Write-Host "Removed old loose skill copy: $looseSkillDir" -ForegroundColor DarkGray
        }
    }
}

# Safely remove existing plugin directory OR junction (NEVER recurse into a ReparsePoint target!)
if (Test-Path $pluginDir) {
    $existing = Get-Item -Path $pluginDir -Force
    $isReparse = [bool]($existing.Attributes -band [System.IO.FileAttributes]::ReparsePoint)
    if ($isReparse) {
        [System.IO.Directory]::Delete($pluginDir)
        Write-Host "Removed existing junction: $pluginDir" -ForegroundColor DarkGray
    } else {
        Remove-Item -Recurse -Force $pluginDir
        Write-Host "Removed existing copied plugin folder: $pluginDir" -ForegroundColor DarkGray
    }
}

if ($Copy) {
    New-Item -ItemType Directory -Force -Path $pluginDir | Out-Null
    Copy-Item -Force (Join-Path $repoRoot 'plugin.json') (Join-Path $pluginDir 'plugin.json')
    if (Test-Path (Join-Path $repoRoot 'README.md')) {
        Copy-Item -Force (Join-Path $repoRoot 'README.md') (Join-Path $pluginDir 'README.md')
    }
    Copy-Item -Recurse -Force (Join-Path $repoRoot 'rules') (Join-Path $pluginDir 'rules')
    Copy-Item -Recurse -Force (Join-Path $repoRoot 'skills') (Join-Path $pluginDir 'skills')
    Write-Host "`nCopied dev-standards plugin to $pluginDir" -ForegroundColor Green
} else {
    New-Item -ItemType Junction -Path $pluginDir -Target $repoRoot | Out-Null
    Write-Host "`nLinked dev-standards plugin (zero-copy junction):" -ForegroundColor Green
    Write-Host "  $pluginDir  -->  $repoRoot" -ForegroundColor Cyan
}

if ($IncludeHooks) {
    $targetHooksJson = Join-Path $configRoot 'hooks.json'
    $targetGuardScript = Join-Path $configRoot 'safety-guard.ps1'

    if (Test-Path $targetHooksJson) {
        Write-Warning "Existing hooks.json detected at $targetHooksJson. Refusing to overwrite."
        Write-Host "To enable manually, merge the 'setup-safety-guard' entry from '$sourceHooksRoot\hooks.json' into '$targetHooksJson' and copy '$sourceHooksRoot\safety-guard.ps1' to '$configRoot'." -ForegroundColor Yellow
    } else {
        Copy-Item -Force (Join-Path $sourceHooksRoot 'hooks.json') $targetHooksJson
        Copy-Item -Force (Join-Path $sourceHooksRoot 'safety-guard.ps1') $targetGuardScript
        Write-Host "Installed opt-in safety hooks to $configRoot" -ForegroundColor Green
    }
}
