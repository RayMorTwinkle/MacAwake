#!/bin/bash
# MacAwake 核心断言与隔离回放（CLT 环境无需 XCTest）
# 用法: ./scripts/run-tests.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> swift build -c release --product MacAwakeTests"
swift build -c release --product MacAwakeTests

"$ROOT/.build/release/MacAwakeTests"

echo "==> 定时输入与合盖统计事件回放"
"$ROOT/scripts/replay-reliability.sh"

echo "==> 电源文本回放"
"$ROOT/Tools/PowerReplay/run.sh"

echo "==> 菜单与会话控制器回放"
exec "$ROOT/Tools/SessionReplay/run.sh"
