#!/usr/bin/env bash
# Circuit examples live under beacon-light-client/circom/test/*/data.
# Relay downloads live in the repository-root data/ directory.
# `git check-ignore --no-index` applies the exclude rules even to paths
# that are already tracked, which is what hides a newly added test case.

set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

must_track=(
  beacon-light-client/circom/test/pow/data
  beacon-light-client/circom/test/pow/data/case01/input.json
  beacon-light-client/circom/test/pow/data/case01/output.json
  beacon-light-client/circom/test/ssz_num/data/case02/input.json
  beacon-light-client/circom/test/ssz_num/data/case02/output.json
  beacon-light-client/circom/test/is_supermajority/data/is_super/input.json
  beacon-light-client/circom/test/is_valid_merkle_branch/data/case01/input.json
  beacon-light-client/circom/test/aggregate_bitmask_N3/data/only_last/output.json
  beacon-light-client/circom/test/compress/data/case01/input.json
  beacon-light-client/circom/test/pow/data/case99/input.json
)

must_ignore=(
  data/light_client.zkey
  data/light_client.dat
  data/redis-server/redis.log
)

failed=0

for path in "${must_track[@]}"; do
  if git check-ignore --no-index -q -- "$path"; then
    echo "FAIL: git check-ignore ignores circuit test data: $path"
    git check-ignore --no-index -v -- "$path" || true
    failed=1
  else
    echo "ok (not ignored): $path"
  fi
done

for path in "${must_ignore[@]}"; do
  if git check-ignore --no-index -q -- "$path"; then
    echo "ok (ignored runtime data): $path"
  else
    echo "FAIL: git check-ignore does not ignore runtime data: $path"
    failed=1
  fi
done

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

echo "circuit test data is not ignored; runtime data/ is ignored"
