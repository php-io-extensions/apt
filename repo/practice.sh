#!/bin/bash
# Serves a built repository from a container and installs packages from it on each architecture, the way a
# user would. The repository is public/, or practice/ with REPO=practice.
# practice.sh <release> <package>... e.g. practice.sh trixie php8.4-epoll php8.4-zts-epoll
# The release is one of the first column of ../releases, and the install runs in that release's image.
# Each package must be an extension or a set from ../sets; the check is that the PHP it was built for has the
# extension, or every extension of the set, loaded.
# PLATFORMS narrows the Docker platforms tried, e.g. PLATFORMS=linux/amd64.
set -euo pipefail

DISTRO="${1:?usage: practice.sh <release> <package>...}"
shift
[ "$#" -gt 0 ] || { echo "usage: practice.sh <release> <package>..." >&2; exit 1; }
PACKAGES="$*"
DOCKER_CONTEXT_NAME="${DOCKER_CONTEXT_NAME:-gamingpc}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$HERE/.."
SERVER="apt-repo-serve-$$"

REPO="${REPO:-public}"
IMAGE="$(awk -v release="$DISTRO" '$1 == release { print $2 }' "$ROOT/releases")"
[ -n "$IMAGE" ] || { echo "$DISTRO is not listed in $ROOT/releases" >&2; exit 1; }
[ -f "$ROOT/$REPO/key.gpg" ] || { echo "No repository in $REPO/: build it with repo/build.sh" >&2; exit 1; }

# One "<php> <extension>" line per check: php8.4-epoll is php8.4 epoll, and a set is one line per extension it lists
CHECKS=""
for package in "$@"; do
    php="$(echo "$package" | sed -E 's/^(php[0-9.]+(-zts)?)-.*/\1/')"
    rest="${package#"$php"-}"
    if [ -f "$ROOT/sets/$rest" ]; then
        flavour=nts
        [[ "$php" == *-zts ]] && flavour=zts
        extensions="$(awk -v key="$flavour" '$1 == key { $1 = ""; print }' "$ROOT/sets/$rest")"
    else
        extensions="${rest//-/_}"
    fi
    for extension in $extensions; do
        CHECKS+="$php $extension"$'\n'
    done
done

docker() { command docker --context "$DOCKER_CONTEXT_NAME" "$@"; }
trap 'docker stop -t 1 "$SERVER" > /dev/null 2>&1 || true' EXIT

docker run -d --rm --name "$SERVER" python:3-slim python -m http.server 8000 --directory /repo > /dev/null
docker exec "$SERVER" mkdir -p /repo
docker cp "$ROOT/$REPO/." "$SERVER:/repo/"

failed=0
for platform in ${PLATFORMS:-linux/amd64 linux/arm64 linux/arm/v7}; do
    echo "== $platform"
    if ! docker run --rm --platform "$platform" --network "container:$SERVER" \
        -e DISTRO="$DISTRO" -e PACKAGES="$PACKAGES" -e CHECKS="$CHECKS" \
        -e PHP_SOURCE="$(cat "$ROOT/extensions/php-source.sh")" "$IMAGE" bash -c '
            set -eu
            export DEBIAN_FRONTEND=noninteractive
            printf "%s\n" "$PHP_SOURCE" | sh -s -- $(echo "$PACKAGES" | tr " " "\n" | sed -E "s/^php([0-9.]+)-.*/\1/" | sort -u)
            apt-get install -y -qq --no-install-recommends curl ca-certificates > /dev/null
            mkdir -p /etc/apt/keyrings
            curl -fsSo /etc/apt/keyrings/php-io-extensions.gpg http://localhost:8000/key.gpg
            echo "deb [signed-by=/etc/apt/keyrings/php-io-extensions.gpg] http://localhost:8000 $DISTRO main" \
                > /etc/apt/sources.list.d/php-io-extensions.list
            apt-get update -qq
            apt-get install -y -qq $PACKAGES > /dev/null
            while read -r php extension; do
                [ -n "$php" ] || continue
                printf "%s %s: " "$php" "$extension"
                "$php" -r "echo phpversion(\"$extension\") ?: \"NOT LOADED\", PHP_EOL;"
                "$php" -r "exit(extension_loaded(\"$extension\") ? 0 : 1);"
            done <<< "$CHECKS"
        '; then
        failed=1
    fi
done

exit "$failed"
