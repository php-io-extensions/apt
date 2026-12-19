#!/bin/bash
# Runs inside build.sh's container: inside.sh <distro>... with the secret key on stdin, or nothing for a
# throwaway key. Reads /debs-<distro>/, adds the set packages to it, writes the signed repository to /repo/.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update -qq
apt-get install -y -qq --no-install-recommends reprepro gnupg > /dev/null

KEY="$(cat)"
if [ -n "$KEY" ]; then
    printf '%s\n' "$KEY" | gpg --batch --import
else
    gpg --batch --passphrase '' --quick-generate-key 'php-io-extensions practice' ed25519 sign never
fi
FINGERPRINT="$(gpg --list-secret-keys --with-colons | awk -F: '$1 == "fpr" { print $10; exit }')"

mkdir -p /repo/conf
: > /repo/conf/distributions
for distro in "$@"; do
    cat >> /repo/conf/distributions <<EOF
Origin: php-io-extensions
Label: php-io-extensions
Codename: $distro
Components: main
Architectures: amd64 arm64 armhf
SignWith: $FINGERPRINT

EOF
done

# The set packages, made from what is in /debs-<distro>/ and written beside it
bash /sets.sh "$@"

for distro in "$@"; do
    reprepro -b /repo includedeb "$distro" /debs-"$distro"/*.deb
done

# What a user's machine needs: the packages, the signed lists and the public key
gpg --export "$FINGERPRINT" > /repo/key.gpg
mv /repo/conf /repo/db /tmp/
find /repo -maxdepth 2
