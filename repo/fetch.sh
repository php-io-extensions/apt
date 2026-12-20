#!/bin/bash
# Downloads published packages into dist/<release>/: fetch.sh [<pattern> [<architecture>]]
# RELEASE names the distribution release; trixie when unset.
# <pattern> is an extended regular expression on the file name; without one, every published package.
# A file already in dist/ is left as it is. Each download is checked against the checksum in the signed list.
set -euo pipefail

PATTERN="${1:-.}"
case "${2:-}" in
    '') ARCHES=(amd64 arm64 armhf) ;;
    amd64|arm64|armhf) ARCHES=("$2") ;;
    *) echo "Unknown architecture: $2" >&2; exit 1 ;;
esac
APT_REPO_URL="${APT_REPO_URL:-https://php-io-extensions.github.io/apt}"
DISTRO="${RELEASE:-trixie}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/../dist/$DISTRO"
mkdir -p "$OUT"

# Use a file so curl can discard a partial response before retrying.
INDEX="$(mktemp)"
trap 'rm -f "$INDEX"' EXIT
download() {
    echo "Fetching $1" >&2
    curl -fsSL --retry 4 --retry-max-time 90 -o "$2" "$1"
}

for arch in "${ARCHES[@]}"; do
    download "$APT_REPO_URL/dists/$DISTRO/main/binary-$arch/Packages" "$INDEX"
    awk '$1 == "Filename:" { path = $2 } $1 == "SHA256:" { print $2, path }' "$INDEX"
done | sort -u | while read -r sha256 path; do
    file="$(basename "$path")"
    [[ "$file" =~ $PATTERN ]] || continue
    [ -f "$OUT/$file" ] && continue

    download "$APT_REPO_URL/$path" "$OUT/$file.part"
    if [ "$(shasum -a 256 "$OUT/$file.part" | cut -d ' ' -f 1)" != "$sha256" ]; then
        rm -f "$OUT/$file.part"
        echo "Checksum mismatch for $file" >&2
        exit 1
    fi
    mv "$OUT/$file.part" "$OUT/$file"
    echo "Fetched $file"
done
