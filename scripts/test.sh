#!/usr/bin/env bash
set -euo pipefail                                         # Stop on any error
echo "==> Running tests"                                  # Log the start
test -f VERSION                                           # A simple check: the VERSION file exists
echo "==> Tests passed"                                   # Log success
