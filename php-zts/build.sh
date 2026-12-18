#!/bin/bash
# Builds the thread-safe PHP packages: build.sh <major.minor> <amd64|arm64|armhf>
# RELEASE names the distribution release, one of the first column of ../releases; trixie when unset.
# The packages land in dist/<release>/ beside this folder.
set -euo pipefail

PHP_SERIES="${1:?usage: build.sh <major.minor> <amd64|arm64|armhf>}"
ARCH="${2:?usage: build.sh <major.minor> <amd64|arm64|armhf>}"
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
read -r PHP_VERSION PHP_SHA256 < <(awk -v mv="$PHP_SERIES" '$1 == mv { print $2, $3 }' "$HERE/versions") \
    || { echo "PHP $PHP_SERIES is not listed in $HERE/versions" >&2; exit 1; }

OUT="$HERE/../dist/$RELEASE"
mkdir -p "$OUT"

docker --context "$DOCKER_CONTEXT_NAME" buildx build --builder "$DOCKER_CONTEXT_NAME" \
    --platform "$PLATFORM" \
    --progress plain \
    --build-arg BASE_IMAGE="$BASE_IMAGE" \
    --build-arg PHP_SERIES="$PHP_SERIES" \
    --build-arg PHP_VERSION="$PHP_VERSION" \
    --build-arg PHP_SHA256="$PHP_SHA256" \
    --build-arg PACKAGE_VERSION="${PHP_VERSION}-${REVISION}+${RELEASE_TAG}" \
    --build-arg BUILD_DATE="$(LC_ALL=C date -u '+%a, %d %b %Y 00:00:00 +0000')" \
    --target packages \
    --output "type=local,dest=$OUT" \
    "$HERE"

rm -f "$OUT/.passed"
ls -l "$OUT"
