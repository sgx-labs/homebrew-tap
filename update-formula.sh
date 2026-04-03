#!/bin/bash
# Update the Homebrew formula with checksums from the latest release.
# Usage: ./update-formula.sh v0.12.6
set -euo pipefail

VERSION="${1:?Usage: $0 <version-tag>}"
VERSION_NUM="${VERSION#v}"

echo "Fetching checksums for ${VERSION}..."
CHECKSUMS=$(curl -fsSL "https://github.com/sgx-labs/statelessagent/releases/download/${VERSION}/sha256sums.txt")

get_sha() {
  echo "$CHECKSUMS" | grep "$1" | awk '{print $1}'
}

DARWIN_ARM64=$(get_sha "same-darwin-arm64")
LINUX_AMD64=$(get_sha "same-linux-amd64")
LINUX_ARM64=$(get_sha "same-linux-arm64")

echo "  darwin-arm64: ${DARWIN_ARM64}"
echo "  linux-amd64:  ${LINUX_AMD64}"
echo "  linux-arm64:  ${LINUX_ARM64}"

FORMULA="Formula/same.rb"

# Update version
sed -i.bak "s/version \"[^\"]*\"/version \"${VERSION_NUM}\"/" "$FORMULA"

# Update checksums (order matters — match the on_macos/on_linux blocks)
# darwin-arm64 appears twice (Intel uses Rosetta)
awk -v darwin="$DARWIN_ARM64" -v linux_amd="$LINUX_AMD64" -v linux_arm="$LINUX_ARM64" '
  /sha256/ { count++
    if (count <= 2) sub(/sha256 "[^"]*"/, "sha256 \"" darwin "\"")
    else if (count == 3) sub(/sha256 "[^"]*"/, "sha256 \"" linux_arm "\"")
    else if (count == 4) sub(/sha256 "[^"]*"/, "sha256 \"" linux_amd "\"")
  }
  { print }
' "$FORMULA" > "$FORMULA.tmp" && mv "$FORMULA.tmp" "$FORMULA"

rm -f "$FORMULA.bak"
echo "Updated ${FORMULA} to ${VERSION_NUM}"
