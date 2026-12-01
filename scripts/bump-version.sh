#!/bin/sh
# Raise one part of MARKETING_VERSION in Config/Version.xcconfig and print the new version.
# Run it on a branch and open a PR; CI never bumps the marketing version.
# Usage: scripts/bump-version.sh [patch|minor|major]   (default: patch)
set -eu

PART="${1:-patch}"
FILE="$(cd "$(dirname "$0")/.." && pwd)/Config/Version.xcconfig"

CURRENT=$(sed -n 's/^MARKETING_VERSION *= *\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\) *$/\1/p' "$FILE")
if [ -z "$CURRENT" ]; then
    echo "No MARKETING_VERSION = X.Y.Z line in $FILE" >&2
    exit 1
fi

MAJOR=$(echo "$CURRENT" | cut -d. -f1)
MINOR=$(echo "$CURRENT" | cut -d. -f2)
PATCH=$(echo "$CURRENT" | cut -d. -f3)

case "$PART" in
    patch) PATCH=$((PATCH + 1)) ;;
    minor) MINOR=$((MINOR + 1)); PATCH=0 ;;
    major) MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
    *) echo "Unknown part: $PART (use patch, minor or major)" >&2; exit 1 ;;
esac

NEW="$MAJOR.$MINOR.$PATCH"
# Write to a temp file then move: BSD and GNU sed disagree on in-place flags
sed "s/^MARKETING_VERSION *= *.*/MARKETING_VERSION = $NEW/" "$FILE" > "$FILE.tmp"
mv "$FILE.tmp" "$FILE"
echo "$NEW"
