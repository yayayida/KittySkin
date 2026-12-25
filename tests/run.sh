#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
./build.command
/usr/bin/xcrun clang -Os -fobjc-arc -framework Foundation tests/validate.m -o build/validate
build/validate
