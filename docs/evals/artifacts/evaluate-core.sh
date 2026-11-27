#!/bin/bash
# 从任一版本目录读取源码。即使回放失败，也编译 GUI 并运行旧版全部断言。
# 用法: bash docs/evals/artifacts/evaluate-core.sh SOURCE_TREE
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
source_tree="$(cd "${1:-$root}" && pwd)"
scratch="$(mktemp -d /tmp/macawake-core-eval.XXXXXXXX)"
trap 'rm -rf "$scratch"' EXIT
export TZ=UTC LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

swift --version
sw_vers
echo "sdk=$(xcrun --show-sdk-version) mode=release TZ=$TZ"
(cd "$source_tree" && shasum -a 256 Sources/MacAwakeCore/{Duration,Session,StatsCore,PowerParsing}.swift)
(cd "$root" && shasum -a 256 Tests/ReliabilityReplay/main.swift scripts/replay-reliability.sh)

echo "=== GUI compile (no launch) ==="
swift build --package-path "$source_tree" --scratch-path "$scratch/build" -c release --product MacAwake
echo "=== Original assertion suite ==="
swift build --package-path "$source_tree" --scratch-path "$scratch/build" -c release --product MacAwakeTests
"$scratch/build/release/MacAwakeTests"
echo "=== Fixed-input replay ==="
bash "$root/scripts/replay-reliability.sh" "$source_tree"
