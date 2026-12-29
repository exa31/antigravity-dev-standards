$ErrorActionPreference = 'Stop'

function Write-HookDecision {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('allow', 'deny', 'ask', 'force_ask')]
        [string]$Decision,
        [string]$Reason
    )

    if ($Reason) {
        @{ decision = $Decision; reason = $Reason } | ConvertTo-Json -Compress
    } else {
        @{ decision = $Decision } | ConvertTo-Json -Compress
    }
    exit 0
}

try {
    $rawInput = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Write-HookDecision -Decision 'allow'
    }

    $payload = $rawInput | ConvertFrom-Json
    $toolName = ''
    $argsObj = $null

    if ($payload.toolCall) {
        $toolName = [string]$payload.toolCall.name
        $argsObj = $payload.toolCall.args
    }

    if ($toolName -eq 'read_file' -and $argsObj -and $argsObj.Path) {
        $fileName = [System.IO.Path]::GetFileName([string]$argsObj.Path)
        $isSecretEnv = ($fileName -match '^(\.env(\..+)?|\.dev\.vars(\..+)?)$')
        $isSafeTemplate = ($fileName -match '\.(example|sample|template)$')

        if ($isSecretEnv -and -not $isSafeTemplate) {
            Write-HookDecision -Decision 'deny' -Reason 'Blocked reading secret env file to prevent credential leakage into agent context. Read .env.example or list key names only.'
        }
    }

    if ($toolName -eq 'run_command' -and $argsObj -and $argsObj.CommandLine) {
        $cmd = [string]$argsObj.CommandLine

        # Check each semicolon-separated command segment for raw secret env dumps
        $segments = $cmd -split ';'
        foreach ($seg in $segments) {
            $isReader = ($seg -match '(^|[|\s])(cat|type|get-content|gc|more|head|tail)\b')
            $hasEnvTarget = ($seg -match '(^|[\s"''\\/])(\.env(\.[A-Za-z0-9_-]+)?|\.dev\.vars(\.[A-Za-z0-9_-]+)?)(?=$|[\s"''\\/])')
            $isSafeTemplate = ($seg -match '(\.env|\.dev\.vars)(\.[A-Za-z0-9_-]+)*\.(example|sample|template)(?=$|[\s"''\\/])')
            $stripsToKeyOnly = ($seg -match '\(\s*\$_\s*-split\s*[''"]=[''"][^)]*\)\s*\[0\]')

            if ($isReader -and $hasEnvTarget -and -not $isSafeTemplate -and -not $stripsToKeyOnly) {
                Write-HookDecision -Decision 'deny' -Reason 'Blocked printing raw secret env file contents. Inspect key names only or read .env.example.'
            }
        }

        # Prompt before destructive or bypass Git commands
        $isForcePush = ($cmd -match '\bgit\s+push\b[^\r\n;&|]*\s(--force(?!-with-lease)\b|-f\b)')
        $isHardReset = ($cmd -match '\bgit\s+reset\s+--hard\b')
        $isCleanForce = ($cmd -match '\bgit\s+clean\b[^\r\n;&|]*\s-[a-zA-Z]*f')
        $isNoVerify = ($cmd -match '\bgit\s+[^\r\n;&|]*--no-verify\b')

        if ($isForcePush -or $isHardReset -or $isCleanForce -or $isNoVerify) {
            Write-HookDecision -Decision 'ask' -Reason 'Destructive or hook-bypassing Git command detected. Please confirm before executing.'
        }
    }

    Write-HookDecision -Decision 'allow'
} catch {
    # Fail open on malformed input so a hook error never bricks tool execution
    Write-HookDecision -Decision 'allow'
}
