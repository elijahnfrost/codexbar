#!/bin/bash
# Build src/, a CodexBar checkout with menu.patch applied, as upstream's CI does, and check that the app stays open
# as upstream's release smoke test does. The workflow runs it from its workspace, and so does Claude Code there.
set -euo pipefail
cd "$(dirname "$0")/../../src"
if git diff --quiet -- Sources; then
  echo "src/ has no change to Sources, so menu.patch did not apply." >&2
  exit 1
fi
ARCHES="${ARCHES:-arm64}" CODEXBAR_SIGNING=adhoc ./Scripts/package_app.sh release
home="$(mktemp -d)"
env -u GH_TOKEN -u GITHUB_TOKEN -u CLAUDE_CODE_OAUTH_TOKEN HOME="$home" CFFIXED_USER_HOME="$home" \
  CodexBar.app/Contents/MacOS/CodexBar &
app=$!
sleep 10
if ! kill -0 "$app" 2>/dev/null; then
  echo "CodexBar exited within 10 seconds of launch." >&2
  exit 1
fi
kill "$app"
wait "$app" || true
echo "CodexBar built and stayed open."
