#!/bin/bash
# Builds an extension's packages: build.sh <extension> <major.minor> <amd64|arm64|armhf> [<git ref>]
# The extension is the repository of that name beside this one, or the one EXTENSION_SOURCE points at, at HEAD
# unless a ref is given. The php-zts packages for the same PHP and architecture are taken from dist/<distro>/,
# and downloaded from the published repository when they are not there. Debian packages the build needs
# besides PHP are listed one a line in extensions/build-depends/<extension>. The packages land in
# dist/<distro>/.
set -euo pipefail

USAGE="usage: build.sh <extension> <major.minor> <amd64|arm64|armhf> [<git ref>]"
EXTENSION="${1:?$USAGE}"
PHP_SERIES="${2:?$USAGE}"
ARCH="${3:?$USAGE}"
REF="${4:-HEAD}"
DOCKER_CONTEXT_NAME="${DOCKER_CONTEXT_NAME:-gamingpc}"
DEBIAN=trixie
DEBIAN_TAG=deb13
REVISION=1

case "$ARCH" in
    amd64|arm64) PLATFORM="linux/$ARCH" ;;
    armhf)       PLATFORM="linux/arm/v7" ;;
    *)           echo "Unknown architecture: $ARCH" >&2; exit 1 ;;
esac

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/../dist/$DEBIAN"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/zts"

# A clone holds committed files only, with the tests that a distribution archive leaves out
git clone --quiet "${EXTENSION_SOURCE:-$HERE/../../$EXTENSION}" "$WORK/source"
git -C "$WORK/source" checkout --quiet "$REF"
rm -rf "$WORK/source/.git"

VERSION="$(sed -nE 's/^#define PHP_[A-Z0-9_]+_VERSION "([^"]+)".*/\1/p' "$WORK"/source/*.h | head -1)"
[ -n "$VERSION" ] || { echo "No PHP_*_VERSION in the headers of $EXTENSION" >&2; exit 1; }

if ! ls "$OUT/php${PHP_SERIES}-zts-dev_"*"_${ARCH}.deb" > /dev/null 2>&1; then
    "$HERE/../repo/fetch.sh" "^php${PHP_SERIES}-zts(-dev)?_.*_${ARCH}\.deb\$"
fi
cp "$OUT/php${PHP_SERIES}-zts_"*"_${ARCH}.deb" "$OUT/php${PHP_SERIES}-zts-dev_"*"_${ARCH}.deb" "$WORK/zts/" \
    || { echo "No php${PHP_SERIES}-zts for $ARCH is built or published: php-zts/build.sh $PHP_SERIES $ARCH" >&2; exit 1; }

BUILD_DEPENDS=""
if [ -f "$HERE/build-depends/$EXTENSION" ]; then
    BUILD_DEPENDS="$(grep -vE '^[[:space:]]*(#|$)' "$HERE/build-depends/$EXTENSION" | tr '\n' ' ')"
fi

docker --context "$DOCKER_CONTEXT_NAME" buildx build --builder "$DOCKER_CONTEXT_NAME" \
    --platform "$PLATFORM" \
    --progress plain \
    --build-context "source=$WORK/source" \
    --build-context "zts=$WORK/zts" \
    --build-arg DEBIAN="$DEBIAN" \
    --build-arg PHP_SERIES="$PHP_SERIES" \
    --build-arg BUILD_DEPENDS="$BUILD_DEPENDS" \
    --build-arg PACKAGE_VERSION="${VERSION}-${REVISION}+${DEBIAN_TAG}" \
    --build-arg BUILD_DATE="$(LC_ALL=C date -u '+%a, %d %b %Y 00:00:00 +0000')" \
    --target packages \
    --output "type=local,dest=$OUT" \
    "$HERE"

rm -f "$OUT/.passed"
ls -l "$OUT"
