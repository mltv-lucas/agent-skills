#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

PATTERN='(FWD_Cube|fwd-cube-feed|cube-exp-case|cube-proc-agent|cube-be-task|itdlmk|GlobalProtect|jira_add_comment|Azure DevOps|tsgo\.cube-fe|tsconfig\.cube-fe|onedrive folder)'

if grep -rnEI --exclude-dir=.git --exclude="check-no-company-context.sh" "$PATTERN" .; then
  echo "ERROR: Potential company-specific context found above. Move it to a local-only *.local.md file!" >&2
  exit 1
fi

echo "OK: No company-specific context detected."
