#!/usr/bin/env bash
set -euo pipefail
actual="$(bash app/hello.sh Jenkins)"
expected="Hello, Jenkins! Version $(cat VERSION)"
if [ "$actual" = "$expected" ]; then
  echo "PASS: greeting output is correct"
else
  echo "FAIL: expected '$expected' but got '$actual'"
  exit 1
fi
