#!/bin/bash
# Downloads published packages into dist/<release>/: fetch.sh [<pattern>]
# RELEASE names the distribution release; trixie when unset.
# <pattern> is an extended regular expression on the file name; without one, every published package.
# A file already in dist/ is left as it is. Each download is checked against the checksum in the signed list.
set -euo pipefail

PATTERN="${1:-.}"
APT_REPO_URL="${APT_REPO_URL:-https://php-io-extensions.github.io/apt}"
DISTRO="${RELEASE:-trixie}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/../dist/$DISTRO"
mkdir -p "$OUT"

for arch in amd64 arm64 armhf; do
    curl -fsSL "$APT_REPO_URL/dists/$DISTRO/main/binary-$arch/Packages" \
        | awk '$1 == "Filename:" { path = $2 } $1 == "SHA256:" { print $2, path }'
done | sort -u | while read -r sha256 path; do
    file="$(basename "$path")"
    [[ "$file" =~ $PATTERN ]] || continue
    [ -f "$OUT/$file" ] && continue

    curl -fsSL -o "$OUT/$file.part" "$APT_REPO_URL/$path"
    if [ "$(shasum -a 256 "$OUT/$file.part" | cut -d ' ' -f 1)" != "$sha256" ]; then
        rm -f "$OUT/$file.part"
        echo "Checksum mismatch for $file" >&2
        exit 1
    fi
    mv "$OUT/$file.part" "$OUT/$file"
    echo "Fetched $file"
done
