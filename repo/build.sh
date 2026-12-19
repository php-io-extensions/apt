#!/bin/bash
# Turns every package in dist/<distro>/ into one signed apt repository: build.sh [<secret key file>]
# The set packages that ../sets defines are made from those packages first, by sets.sh.
# With a key file (an ASCII-armoured secret key, from gpg --export-secret-keys --armor), the repository is
# signed with it and written to public/, the folder that gets published. Without one, a throwaway key is
# made for this run only and the repository is written to practice/, which is never published.
# The work happens in a container on the Docker host; the key goes in through stdin and is never written
# outside that container.
set -euo pipefail

KEY_FILE="${1:-}"
DOCKER_CONTEXT_NAME="${DOCKER_CONTEXT_NAME:-gamingpc}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$HERE/.."
NAME="apt-repo-build-$$"

[ -z "$KEY_FILE" ] || [ -f "$KEY_FILE" ] || { echo "No key file at $KEY_FILE" >&2; exit 1; }
DISTROS="$(cd "$ROOT/dist" && find . -mindepth 1 -maxdepth 1 -type d | sed 's|^\./||' | sort)"
[ -n "$DISTROS" ] || { echo "Nothing in $ROOT/dist to publish" >&2; exit 1; }

docker() { command docker --context "$DOCKER_CONTEXT_NAME" "$@"; }
trap 'docker stop -t 1 "$NAME" > /dev/null 2>&1 || true' EXIT

docker run -d --rm --name "$NAME" debian:trixie sleep infinity > /dev/null
docker cp "$HERE/inside.sh" "$NAME:/inside.sh"
docker cp "$HERE/sets.sh" "$NAME:/sets.sh"
docker cp "$ROOT/sets" "$NAME:/sets"
docker cp "$ROOT/releases" "$NAME:/releases"
docker cp "$ROOT/php-zts/versions" "$NAME:/versions"
for distro in $DISTROS; do
    docker cp "$ROOT/dist/$distro" "$NAME:/debs-$distro"
done

if [ -n "$KEY_FILE" ]; then
    docker exec -i "$NAME" bash /inside.sh $DISTROS < "$KEY_FILE"
else
    docker exec -i "$NAME" bash /inside.sh $DISTROS < /dev/null
fi

if [ -n "$KEY_FILE" ]; then
    TARGET="$ROOT/public"
else
    TARGET="$ROOT/practice"
fi
rm -rf "$TARGET"
mkdir -p "$TARGET"
docker cp "$NAME:/repo/." "$TARGET/"
echo "Repository written to $TARGET"
