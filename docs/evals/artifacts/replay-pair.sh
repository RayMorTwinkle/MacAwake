#!/bin/bash
# 在两个独立来源上复用本提交的评测器，把新日志写入空目录。
set -euo pipefail
export LC_ALL=C LANG=C
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
baseline="${1:-daa8c300ab4f92b758fe357f59b8633ba0689a96}"
after="${2:-WORKTREE}"
results="$(mktemp -d "${TMPDIR:-/tmp}/macawake-results.XXXXXXXX")"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
echo "输出目录 $results"

# 已知基线包含反例，断言回放以 1 退出。要求存在结算行，以免把编译或环境错误当成反例。
run_suite() {
    local label="$1" summary="$2" side="$3" code=0
    shift 3
    "$@" > "$results/$label-$side.txt" 2>&1 || code=$?
    tail -1 "$results/$label-$side.txt"
    grep -Eq "$summary" "$results/$label-$side.txt" || return 2
    if [[ "$side" == after || "$code" != 1 ]]; then return "$code"; fi
}
for side in before after; do
    rev="$baseline"
    if [[ "$side" == after ]]; then rev="$after"; fi
    tree="$root"
    if [[ "$rev" != WORKTREE ]]; then
        tree="$scratch/$side"
        mkdir "$tree"
        git archive "$rev" -- Package.swift Sources Tests | tar -x -C "$tree"
    fi
    run_suite core '^RESULT [0-9]+/[0-9]+ passed$' "$side" bash docs/evals/artifacts/evaluate-core.sh "$tree"
    run_suite power '^passed=[0-9]+ failed=[0-9]+ total=[0-9]+$' "$side" Tools/PowerReplay/run.sh "$rev"
    run_suite menu '^passed=[0-9]+ failed=[0-9]+ total=[0-9]+$' "$side" Tools/SessionReplay/run.sh "$rev"
done
