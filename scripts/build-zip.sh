#!/bin/sh
# Builds dist/veckohandling.zip for upload in Claude (Customize > Skills > Upload skill).
set -e
cd "$(dirname "$0")/.."
mkdir -p dist
rm -f dist/veckohandling.zip
cd plugins/veckohandling/skills
zip -qr ../../../dist/veckohandling.zip veckohandling -x '*.DS_Store'
echo "dist/veckohandling.zip"
