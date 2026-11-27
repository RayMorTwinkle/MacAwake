#!/bin/bash
# 从指定版本取出真实解析器，用当前版本的固定输入验证。退出 1 表示存在错判。
set -euo pipefail
cd "$(dirname "$0")/../.."
revision=${1:-WORKTREE}
parser=Sources/MacAwakeCore/PowerParsing.swift
fixture=Tools/PowerReplay/main.swift
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
if [[ "$revision" == WORKTREE ]]; then
    cp "$parser" "$scratch/PowerParsing.swift"
else
    git show "$revision:$parser" > "$scratch/PowerParsing.swift"
fi
export LC_ALL=C
export TZ=UTC
swiftc --version
sw_vers
echo "sdk=$(xcrun --show-sdk-version) mode=-O TZ=$TZ"
echo "revision=$revision"
shasum -a 256 "$fixture"
(cd "$scratch" && shasum -a 256 PowerParsing.swift)
swiftc -O "$scratch/PowerParsing.swift" "$fixture" -o "$scratch/replay"
"$scratch/replay"
