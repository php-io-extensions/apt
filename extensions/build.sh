#!/bin/bash
# Builds an extension's packages: build.sh <extension> <major.minor> <amd64|arm64|armhf> [<git ref>]
# The extension is the repository EXTENSION_SOURCE points at, or, when unset, the GitHub repository that
# ./upstream lists for it, or else the repository of that name beside this one; at HEAD unless a ref is given.
# RELEASE names the distribution release, one of the first column of ../releases; trixie when unset.
# The php-zts packages for the same PHP, architecture and release are taken from dist/<release>/, and
# downloaded from the published repository when they are not there. The packages land in dist/<release>/.
# A release with no php<major.minor> of its own gets the thread-safe package alone.
set -euo pipefail

USAGE="usage: build.sh <extension> <major.minor> <amd64|arm64|armhf> [<git ref>]"
EXTENSION="${1:?$USAGE}"
PHP_SERIES="${2:?$USAGE}"
ARCH="${3:?$USAGE}"
REF="${4:-HEAD}"
DOCKER_CONTEXT_NAME="${DOCKER_CONTEXT_NAME:-gamingpc}"
RELEASE="${RELEASE:-trixie}"
REVISION=1

case "$ARCH" in
    amd64|arm64) PLATFORM="linux/$ARCH" ;;
    armhf)       PLATFORM="linux/arm/v7" ;;
    *)           echo "Unknown architecture: $ARCH" >&2; exit 1 ;;
esac

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
read -r BASE_IMAGE RELEASE_TAG < <(awk -v release="$RELEASE" '$1 == release { print $2, $3 }' "$HERE/../releases") \
    || { echo "$RELEASE is not listed in $HERE/../releases" >&2; exit 1; }
OUT="$HERE/../dist/$RELEASE"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/zts"

# An extension kept outside php-io-extensions is cloned from its own repository, which is also its homepage
UPSTREAM="$(awk -v extension="$EXTENSION" '$1 == extension { print $2 }' "$HERE/upstream")"
HOMEPAGE="${UPSTREAM:+https://github.com/$UPSTREAM}"
SOURCE="${EXTENSION_SOURCE:-${HOMEPAGE:-$HERE/../../$EXTENSION}}"

# A clone holds committed files only, with the tests that a distribution archive leaves out
git clone --quiet "$SOURCE" "$WORK/source"
git -C "$WORK/source" checkout --quiet "$REF"
rm -rf "$WORK/source/.git"

VERSION="$(sed -nE 's/^#[[:space:]]*define PHP_[A-Z0-9_]+_VERSION "([^"]+)".*/\1/p' "$WORK"/source/*.h | head -1)"
[ -n "$VERSION" ] || { echo "No PHP_*_VERSION in the headers of $EXTENSION" >&2; exit 1; }

if ! ls "$OUT/php${PHP_SERIES}-zts-dev_"*"_${ARCH}.deb" > /dev/null 2>&1; then
    RELEASE="$RELEASE" "$HERE/../repo/fetch.sh" "^php${PHP_SERIES}-zts(-dev)?_.*_${ARCH}\.deb\$" "$ARCH"
fi
cp "$OUT/php${PHP_SERIES}-zts_"*"_${ARCH}.deb" "$OUT/php${PHP_SERIES}-zts-dev_"*"_${ARCH}.deb" "$WORK/zts/" \
    || { echo "No php${PHP_SERIES}-zts for $ARCH is built or published for $RELEASE: RELEASE=$RELEASE php-zts/build.sh $PHP_SERIES $ARCH" >&2; exit 1; }

docker --context "$DOCKER_CONTEXT_NAME" buildx build --builder "$DOCKER_CONTEXT_NAME" \
    --platform "$PLATFORM" \
    --progress plain \
    --build-context "source=$WORK/source" \
    --build-context "zts=$WORK/zts" \
    --build-arg BASE_IMAGE="$BASE_IMAGE" \
    --build-arg PHP_SERIES="$PHP_SERIES" \
    --build-arg PACKAGE_VERSION="${VERSION}-${REVISION}+${RELEASE_TAG}" \
    --build-arg HOMEPAGE="$HOMEPAGE" \
    --build-arg BUILD_DATE="$(LC_ALL=C date -u '+%a, %d %b %Y 00:00:00 +0000')" \
    --target packages \
    --output "type=local,dest=$OUT" \
    "$HERE"

rm -f "$OUT/.passed"
ls -l "$OUT"
