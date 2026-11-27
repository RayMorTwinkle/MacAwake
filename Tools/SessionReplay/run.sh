#!/bin/bash
# Compile the actual menu + controller with isolated in-memory system boundaries.
set -euo pipefail
cd "$(dirname "$0")/../.."
revision=${1:-WORKTREE}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
probe="$PWD/Tools/SessionReplay"
if [[ "$revision" == WORKTREE ]]; then
    cp -R Sources "$scratch/"
else
    git archive "$revision" Sources | tar -x -C "$scratch"
fi
export LC_ALL=C TZ=UTC
swiftc --version
sw_vers
echo "sdk=$(xcrun --show-sdk-version) mode=-O TZ=$TZ"
echo "revision=$revision"
shasum -a 256 Tools/SessionReplay/{Fixtures,MenuProbe}.swift
cd "$scratch"
shasum -a 256 Sources/MacAwake/{AppDelegate,SessionController}.swift
swiftc -O -swift-version 6 -emit-library -static -emit-module -module-name MacAwakeCore Sources/MacAwakeCore/*.swift
app=Sources/MacAwake
cat "$probe/MenuProbe.swift" >> "$app/AppDelegate.swift"
echo 'import AppKit
exit(AppDelegate().replay() == 0 ? 0 : 1)' > main.swift
sources=("$app/AppDelegate.swift" "$app/SessionController.swift" "$app/Icon.swift")
if [[ -f "$app/SessionFeedback.swift" ]]; then sources+=("$app/SessionFeedback.swift"); fi
swiftc -O -swift-version 6 -I . -L . -lMacAwakeCore "${sources[@]}" "$probe/Fixtures.swift" main.swift -o replay
./replay
