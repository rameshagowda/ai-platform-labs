#!/usr/bin/env bash
# Run every local quality gate that CI runs. No Azure calls (tests use mocked providers).
# Usage: scripts/check.sh            Needs: terraform >= 1.9, tflint, trivy, conftest (brew install tflint trivy conftest)
set -euo pipefail
cd "$(dirname "$0")/.."
ROOTS=$(for top in modules platform domain; do if [ -d "$top" ]; then find "$top" -name versions.tf -not -path '*/.terraform/*'; fi; done | xargs -n1 dirname | sort -u)

echo "== fmt";      terraform fmt -recursive -check -diff
for d in $ROOTS; do
  echo "== $d: init/validate/test"
  terraform -chdir="$d" init -backend=false -input=false -no-color >/dev/null
  terraform -chdir="$d" validate -no-color
  if ls "$d"/tests/*.tftest.hcl >/dev/null 2>&1; then terraform -chdir="$d" test -no-color; fi
done
echo "== tflint"
tflint --init --config "$PWD/.tflint.hcl" >/dev/null # separate line: under set -e a failing left side of && would be skipped silently
tflint --recursive --config "$PWD/.tflint.hcl"
echo "== policy rules (conftest verify)"
conftest verify --no-color --policy policy/terraform --data policy/exceptions.yaml
echo "== smoke scripts (syntax)"
for f in tests/smoke/*.sh; do bash -n "$f"; done
echo "== trivy";    trivy config --config trivy.yaml --ignorefile .trivyignore --skip-version-check --quiet .
echo "All checks passed."
