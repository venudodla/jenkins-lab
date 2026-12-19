#!/usr/bin/env bash
# Prints a greeting with the app version.
NAME="${1:-World}"
VERSION_FILE="$(dirname "$0")/../VERSION"
echo "Hello, ${NAME}! Version $(cat "$VERSION_FILE")"
