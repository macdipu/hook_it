#!/usr/bin/env bash
# Full local quality gate: format, analyze, tests.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== format =="
bash scripts/dart.sh format --output=none --set-exit-if-changed lib test tool

echo "== analyze =="
flutter analyze

echo "== import boundaries =="
bash scripts/dart.sh run tool/check_imports.dart

echo "== tests =="
if find test -name '*_test.dart' | grep -q .; then
  flutter test --exclude-tags golden
else
  echo "(no tests yet)"
fi

echo "All checks passed."
