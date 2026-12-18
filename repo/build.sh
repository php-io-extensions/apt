#!/bin/bash
# Turns every package in dist/<distro>/ into one signed apt repository in public/: build.sh [<secret key file>]
# With a key file (an ASCII-armoured secret key, from gpg --export-secret-keys --armor), the repository is
# signed with it. Without one, a throwaway key is made for this run only, for practice.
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
for distro in $DISTROS; do
    docker cp "$ROOT/dist/$distro" "$NAME:/debs-$distro"
done

if [ -n "$KEY_FILE" ]; then
    docker exec -i "$NAME" bash /inside.sh $DISTROS < "$KEY_FILE"
else
    docker exec -i "$NAME" bash /inside.sh $DISTROS < /dev/null
fi

mkdir -p "$ROOT/public"
docker cp "$NAME:/repo/." "$ROOT/public/"
echo "Repository written to $ROOT/public"
