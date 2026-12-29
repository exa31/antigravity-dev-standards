[CmdletBinding()]
param(
    [switch]$Copy,
    [switch]$IncludeHooks
)

$ErrorActionPreference = 'Stop'

$repoRoot = $PSScriptRoot
$sourceSkillsRoot = Join-Path $repoRoot 'skills'
$sourceHooksRoot = Join-Path $repoRoot 'extras\safety-hooks'
$configRoot = Join-Path $env:USERPROFILE '.gemini\config'
$pluginsRoot = Join-Path $configRoot 'plugins'
$targetSkillsRoot = Join-Path $configRoot 'skills'
$pluginDir = Join-Path $pluginsRoot 'dev-standards'

if (-not (Test-Path (Join-Path $repoRoot 'plugin.json'))) {
    throw "plugin.json not found in $repoRoot"
}

New-Item -ItemType Directory -Force -Path $pluginsRoot | Out-Null

# Clean up old loose copies of OUR skills only (never touches unrelated user skills)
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
    foreach ($file in @('plugin.json', 'README.md', 'LICENSE')) {
        $srcFile = Join-Path $repoRoot $file
        if (Test-Path $srcFile) {
            Copy-Item -Force $srcFile (Join-Path $pluginDir $file)
        }
    }
    foreach ($dir in @('assets', 'rules', 'skills')) {
        $srcDir = Join-Path $repoRoot $dir
        if (Test-Path $srcDir) {
            Copy-Item -Recurse -Force $srcDir (Join-Path $pluginDir $dir)
        }
    }
    Write-Host "`nCopied dev-standards plugin to $pluginDir" -ForegroundColor Green
} else {
    New-Item -ItemType Junction -Path $pluginDir -Target $repoRoot | Out-Null
    Write-Host "`nLinked dev-standards plugin (zero-copy junction):" -ForegroundColor Green
    Write-Host "  $pluginDir  -->  $repoRoot" -ForegroundColor Cyan
}

if ($IncludeHooks) {
    $targetHooksJson = Join-Path $configRoot 'hooks.json'
    $targetGuardScript = Join-Path $configRoot 'safety-guard.mjs'
    $srcHooks = Join-Path $sourceHooksRoot 'hooks.json'
    if (-not (Test-Path $srcHooks)) {
        $srcHooks = Join-Path $sourceHooksRoot 'hooks.template.json'
    }

    if (Test-Path $targetHooksJson) {
        Write-Warning "Existing hooks.json detected at $targetHooksJson. Refusing to overwrite."
        Write-Host "To enable manually, merge the 'dev-standards-safety-guard' entry from '$srcHooks' into '$targetHooksJson' and copy '$sourceHooksRoot\safety-guard.mjs' to '$configRoot'." -ForegroundColor Yellow
    } else {
        Copy-Item -Force $srcHooks $targetHooksJson
        Copy-Item -Force (Join-Path $sourceHooksRoot 'safety-guard.mjs') $targetGuardScript
        Write-Host "Installed cross-platform safety hooks to $configRoot (requires Node.js)" -ForegroundColor Green
    }
}
