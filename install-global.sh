#!/usr/bin/env bash
set -euo pipefail

COPY_MODE=false
INCLUDE_HOOKS=false

for arg in "$@"; do
  case "$arg" in
    --copy) COPY_MODE=true ;;
    --include-hooks) INCLUDE_HOOKS=true ;;
    -h|--help)
      echo "Usage: ./install-global.sh [--copy] [--include-hooks]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="${HOME}/.gemini/config"
PLUGINS_ROOT="${CONFIG_ROOT}/plugins"
SKILLS_ROOT="${CONFIG_ROOT}/skills"
PLUGIN_DIR="${PLUGINS_ROOT}/dev-standards"
HOOKS_SRC_DIR="${REPO_ROOT}/extras/safety-hooks"

if [[ ! -f "${REPO_ROOT}/plugin.json" ]]; then
  echo "plugin.json not found in ${REPO_ROOT}" >&2
  exit 1
fi

mkdir -p "${PLUGINS_ROOT}"

# Clean up old loose copies of OUR skills only
if [[ -d "${REPO_ROOT}/skills" ]]; then
  for d in "${REPO_ROOT}/skills"/*; do
    [[ -d "$d" ]] || continue
    name="$(basename "$d")"
    if [[ -d "${SKILLS_ROOT}/${name}" ]]; then
      rm -rf "${SKILLS_ROOT:?}/${name}"
      echo "Removed old loose skill copy: ${SKILLS_ROOT}/${name}"
    fi
  done
fi

# Safely remove existing symlink or copied directory
if [[ -L "${PLUGIN_DIR}" ]]; then
  rm "${PLUGIN_DIR}"
  echo "Removed existing symlink: ${PLUGIN_DIR}"
elif [[ -d "${PLUGIN_DIR}" ]]; then
  rm -rf "${PLUGIN_DIR}"
  echo "Removed existing copied plugin folder: ${PLUGIN_DIR}"
fi

if [[ "${COPY_MODE}" == true ]]; then
  mkdir -p "${PLUGIN_DIR}"
  for f in plugin.json README.md LICENSE; do
    [[ -f "${REPO_ROOT}/${f}" ]] && cp "${REPO_ROOT}/${f}" "${PLUGIN_DIR}/${f}"
  done
  for dir in assets rules skills; do
    [[ -d "${REPO_ROOT}/${dir}" ]] && cp -R "${REPO_ROOT}/${dir}" "${PLUGIN_DIR}/${dir}"
  done
  echo "Copied dev-standards plugin to ${PLUGIN_DIR}"
else
  ln -s "${REPO_ROOT}" "${PLUGIN_DIR}"
  echo "Linked dev-standards plugin (symlink):"
  echo "  ${PLUGIN_DIR}  -->  ${REPO_ROOT}"
fi

if [[ "${INCLUDE_HOOKS}" == true ]]; then
  TARGET_HOOKS="${CONFIG_ROOT}/hooks.json"
  TARGET_GUARD="${CONFIG_ROOT}/safety-guard.mjs"
  SRC_HOOKS="${HOOKS_SRC_DIR}/hooks.json"
  [[ -f "${SRC_HOOKS}" ]] || SRC_HOOKS="${HOOKS_SRC_DIR}/hooks.template.json"

  if [[ -f "${TARGET_HOOKS}" ]]; then
    echo "Warning: Existing ${TARGET_HOOKS} detected. Refusing to overwrite." >&2
    echo "Merge 'dev-standards-safety-guard' from ${SRC_HOOKS} and copy ${HOOKS_SRC_DIR}/safety-guard.mjs to ${CONFIG_ROOT}." >&2
  else
    cp "${SRC_HOOKS}" "${TARGET_HOOKS}"
    cp "${HOOKS_SRC_DIR}/safety-guard.mjs" "${TARGET_GUARD}"
    chmod +x "${TARGET_GUARD}"
    echo "Installed cross-platform safety hooks to ${CONFIG_ROOT} (requires Node.js)"
  fi
fi
