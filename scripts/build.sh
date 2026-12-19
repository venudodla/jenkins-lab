#!/usr/bin/env bash
set -euo pipefail
rm -rf dist
mkdir -p dist
tar -czf "dist/hello-$(cat VERSION).tar.gz" app VERSION
echo "Built package:"
ls -l dist
