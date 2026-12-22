#!/usr/bin/env bash
set -euo pipefail                                         # Stop on any error, so Jenkins turns red

NAME="${APP_NAME:-hello-app}"                             # App name from Jenkins, or a default
VERSION="${APP_VERSION:-$(cat VERSION 2>/dev/null || echo 0.0.0)}"   # Version from Jenkins, else VERSION file, else 0.0.0

echo "==> Building ${NAME} ${VERSION}"                    # Log what we build

rm -rf dist                                               # Start clean
mkdir -p dist/pkg                                         # Staging folder for package contents

if [ -d app ]; then                                       # If the repo has an app/ folder...
  cp -r app/. dist/pkg/                                   # ...copy it into the package
fi

echo "${NAME} ${VERSION}" > dist/pkg/version.txt          # Record what was built
date -u +"built at %Y-%m-%dT%H:%M:%SZ" >> dist/pkg/version.txt   # Add the UTC build time

tar -czf "dist/${NAME}-${VERSION}.tar.gz" -C dist/pkg .   # Pack into dist/NAME-VERSION.tar.gz (what stash expects)

test -s "dist/${NAME}-${VERSION}.tar.gz"                  # Fail if the package is missing or empty

echo "==> Output:"                                        # Log the result
ls -l dist                                                # Show the files
