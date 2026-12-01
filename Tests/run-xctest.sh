#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
workspace=.swiftpm/xcode/package.xcworkspace
mkdir -p "$workspace"
cat > "$workspace/contents.xcworkspacedata" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<Workspace version = "1.0">
   <FileRef location = "self:"></FileRef>
</Workspace>
XML

xcodebuild test \
  -workspace "$workspace" \
  -scheme TossPayments \
  -destination "${1:-platform=iOS Simulator,name=iPhone 17}"
