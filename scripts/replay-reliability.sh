#!/bin/bash
# 回放当前或指定源码树。直接编译 Core，避开真实设置、日志和电池数据。
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
source_tree="${1:-$root}"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
swiftc -O "$source_tree"/Sources/MacAwakeCore/{Duration,Session,StatsCore,PowerParsing}.swift \
    "$root/Tests/ReliabilityReplay/main.swift" -o "$out/replay"
"$out/replay"
