#!/bin/bash
# Wait for every other GitHub Actions check on a commit to finish; fail if any of them failed.
# Workflows run only when their paths change, so this one always-on check stands in for all of
# them as the required status check.
#
# Usage: ci-gate.sh <owner/repo> <commit-sha> <name-of-this-check>
# Needs GH_TOKEN with checks:read. Other apps (Codecov, Snyk) are not counted.
set -euo pipefail

repo="$1"
sha="$2"
self="$3"
timeout_secs="${CI_GATE_TIMEOUT:-2700}"
interval_secs="${CI_GATE_INTERVAL:-20}"
settle_secs="${CI_GATE_SETTLE:-60}"

# Let workflows triggered by the same event register their jobs first
sleep "${settle_secs}"
deadline=$(( $(date +%s) + timeout_secs ))

while true; do
  runs=$(gh api --paginate "repos/${repo}/commits/${sha}/check-runs?per_page=100" \
    --jq ".check_runs[] | select(.app.slug == \"github-actions\" and .name != \"${self}\")
          | [.name, .status, (.conclusion // \"\")] | @tsv")
  failed=$(awk -F'\t' '$2 == "completed" && $3 !~ /^(success|skipped|neutral)$/' <<< "${runs}")
  pending=$(awk -F'\t' '$2 != "completed"' <<< "${runs}")

  if [[ -n "${failed}" ]]; then
    echo "ERROR: failed checks:"; echo "${failed}"; exit 1
  fi
  if [[ -z "${pending}" ]]; then
    echo "All checks passed:"; echo "${runs}"; exit 0
  fi
  if (( $(date +%s) > deadline )); then
    echo "ERROR: timed out waiting for:"; echo "${pending}"; exit 1
  fi
  echo "Waiting for $(wc -l <<< "${pending}") check(s)..."
  sleep "${interval_secs}"
done
