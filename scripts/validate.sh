#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Validate Terraform configuration across all environments
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENVIRONMENTS_DIR="${PROJECT_ROOT}/environments"

echo "=== Terraform Validation ==="
echo ""

ERRORS=0

for env_dir in "${ENVIRONMENTS_DIR}"/*/; do
  env_name=$(basename "$env_dir")
  echo "--- Validating environment: ${env_name} ---"

  cd "$env_dir"

  if ! terraform fmt -check -recursive . > /dev/null 2>&1; then
    echo "  [FAIL] Formatting issues detected in ${env_name}"
    terraform fmt -check -recursive .
    ERRORS=$((ERRORS + 1))
  else
    echo "  [OK] Formatting"
  fi

  if ! terraform init -backend=false > /dev/null 2>&1; then
    echo "  [FAIL] Init failed in ${env_name}"
    ERRORS=$((ERRORS + 1))
  else
    if ! terraform validate > /dev/null 2>&1; then
      echo "  [FAIL] Validation failed in ${env_name}"
      terraform validate
      ERRORS=$((ERRORS + 1))
    else
      echo "  [OK] Validation"
    fi
  fi

  echo ""
done

if [ $ERRORS -gt 0 ]; then
  echo "=== FAILED: ${ERRORS} error(s) found ==="
  exit 1
else
  echo "=== PASSED: All environments valid ==="
  exit 0
fi
