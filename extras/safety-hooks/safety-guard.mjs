#!/usr/bin/env node
/**
 * Cross-platform PreToolUse safety guard for Antigravity (Windows / macOS / Linux).
 * Zero external dependencies. Fails open on malformed/empty input so a hook error
 * never bricks tool execution.
 */

function emit(decision, reason) {
  const out = reason ? { decision, reason } : { decision };
  process.stdout.write(JSON.stringify(out) + '\n');
  process.exit(0);
}

function getBaseName(filePath) {
  const parts = String(filePath).split(/[\\/]+/);
  return parts[parts.length - 1] || '';
}

function isSecretEnvFileName(name) {
  const isEnv = /^(\.env(\..+)?|\.dev\.vars(\..+)?)$/i.test(name);
  const isTemplate = /\.(example|sample|template)$/i.test(name);
  return isEnv && !isTemplate;
}

function isEnvDumpSegment(seg) {
  const isReader = /(^|[|\s])(cat|type|get-content|gc|more|less|head|tail)\b/i.test(seg);
  const hasEnvTarget = /(^|[\s"'\\/])(\.env(\.[A-Za-z0-9_-]+)?|\.dev\.vars(\.[A-Za-z0-9_-]+)?)(?=$|[\s"'\\/])/i.test(seg);
  const isSafeTemplate = /(\.env|\.dev\.vars)(\.[A-Za-z0-9_-]+)*\.(example|sample|template)(?=$|[\s"'\\/])/i.test(seg);
  const stripsToKeysOnly =
    /\(\s*\$_\s*-split\s*['"]=['"][^)]*\)\s*\[0\]/i.test(seg) ||
    /\bcut\s+-d\s*['"]?=['"]?\s+-f\s*1\b/i.test(seg) ||
    /\bawk\s+-F\s*['"]?=['"]?\s+['"]\{print\s+\$1\}['"]/i.test(seg);

  return isReader && hasEnvTarget && !isSafeTemplate && !stripsToKeysOnly;
}

function isDestructiveGit(seg) {
  const forcePush = /\bgit\s+push\b[^\r\n;&|]*\s(--force(?!-with-lease)\b|-f\b)/i.test(seg);
  const hardReset = /\bgit\s+reset\s+--hard\b/i.test(seg);
  const cleanForce = /\bgit\s+clean\b[^\r\n;&|]*\s-[a-zA-Z]*f/i.test(seg);
  const noVerify = /\bgit\s+[^\r\n;&|]*--no-verify\b/i.test(seg);
  return forcePush || hardReset || cleanForce || noVerify;
}

function isDestructiveDbOrFs(seg) {
  const dropDb = /\bDROP\s+(TABLE|DATABASE|SCHEMA)\b/i.test(seg);
  const truncateDb = /\bTRUNCATE\s+(TABLE\s+)?[A-Za-z0-9_"`.]+/i.test(seg);
  const migrateReset = /\b(prisma\s+migrate\s+reset|migrate:fresh|db:reset|db:drop|supabase\s+db\s+reset)\b/i.test(seg);
  const rmRf =
    /\brm\b[^\r\n;&|]*(\s-[a-zA-Z]*r[a-zA-Z]*f|\s-[a-zA-Z]*f[a-zA-Z]*r)/i.test(seg) ||
    (/\brm\b/i.test(seg) && /\s(-r|-R|--recursive)\b/.test(seg) && /\s(-f|--force)\b/.test(seg));
  const psRemoveForce =
    /\bRemove-Item\b/i.test(seg) && /\s-Recurse\b/i.test(seg) && /\s-Force\b/i.test(seg);

  return dropDb || truncateDb || migrateReset || rmRf || psRemoveForce;
}

function tokenizeArgs(argStr) {
  return (argStr.match(/"[^"]*"|'[^']*'|[^\s]+/g) || []).filter(Boolean);
}

function hasNonFlagArg(argStr) {
  const tokens = tokenizeArgs(argStr);
  return tokens.some((t) => !t.startsWith('-'));
}

function isPackageAddCommand(seg) {
  const trimmed = seg.trim();

  // npm install/i/add <pkg> (allow bare npm install / npm ci / npm i)
  let m = trimmed.match(/^npm\s+(install|i|add)(?:\s+(.*))?$/i);
  if (m) {
    return hasNonFlagArg(m[2] || '');
  }

  // pnpm / yarn / bun / cargo / poetry / uv / flutter / dart / composer explicit adds
  if (/^(pnpm|yarn|bun|cargo|poetry|uv)\s+add\s+\S+/i.test(trimmed)) return true;
  if (/^(flutter|dart)\s+pub\s+add\s+\S+/i.test(trimmed)) return true;
  if (/^composer\s+require\s+\S+/i.test(trimmed)) return true;
  if (/^go\s+get\s+\S+/i.test(trimmed)) return true;

  // pip install <pkg> (allow -r/--requirement <file> and -e .)
  m = trimmed.match(/^pip3?\s+install(?:\s+(.*))?$/i);
  if (m) {
    const tokens = tokenizeArgs(m[1] || '');
    for (let i = 0; i < tokens.length; i++) {
      const tok = tokens[i];
      if (tok === '-r' || tok === '--requirement' || tok === '-c' || tok === '--constraint') {
        i++; // skip filename argument
        continue;
      }
      if (tok === '-e' || tok === '--editable') {
        const next = tokens[i + 1];
        if (next === '.' || next === './') {
          i++;
          continue;
        }
        return true;
      }
      if (tok.startsWith('-')) continue;
      return true;
    }
    return false;
  }

  return false;
}

function evaluate(payload) {
  const toolName = String(payload?.toolCall?.name || '');
  const args = payload?.toolCall?.args || {};

  if (toolName === 'read_file' && args.Path) {
    const name = getBaseName(args.Path);
    if (isSecretEnvFileName(name)) {
      return emit(
        'deny',
        'Blocked reading secret env file to prevent credential leakage into agent context. Read .env.example or list key names only.'
      );
    }
  }

  if (toolName === 'run_command' && args.CommandLine) {
    const cmd = String(args.CommandLine);
    const segments = cmd.split(/\s*(?:;|&&|\|\||\r?\n)\s*/).filter(Boolean);

    for (const seg of segments) {
      if (isEnvDumpSegment(seg)) {
        return emit(
          'deny',
          'Blocked printing raw secret env file contents. Inspect key names only or read .env.example.'
        );
      }
    }

    for (const seg of segments) {
      if (isDestructiveGit(seg)) {
        return emit(
          'ask',
          'Destructive or hook-bypassing Git command detected. Please confirm before executing.'
        );
      }
      if (isDestructiveDbOrFs(seg)) {
        return emit(
          'ask',
          'Destructive database or filesystem command detected. Please confirm before executing.'
        );
      }
      if (isPackageAddCommand(seg)) {
        return emit(
          'ask',
          'New dependency installation/addition detected. Please confirm before adding packages.'
        );
      }
    }
  }

  return emit('allow');
}

let raw = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (chunk) => {
  raw += chunk;
});
process.stdin.on('end', () => {
  try {
    if (!raw.trim()) return emit('allow');
    const payload = JSON.parse(raw);
    return evaluate(payload);
  } catch {
    return emit('allow');
  }
});
process.stdin.on('error', () => emit('allow'));
