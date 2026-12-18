#!/bin/sh
# Makes php<series> installable here where it can be: php-source.sh <major.minor>...
# A series the release does not carry comes from packages.sury.org, which is where its users get it, on
# Debian and on Ubuntu alike. Where that archive has nothing for this release, the system is left as it is
# and php<series> stays uninstallable.
set -eu
export DEBIAN_FRONTEND=noninteractive

apt-get update -qq
for series in "$@"; do
    if [ -n "$(apt-cache search --names-only "^php${series}-cli\$")" ]; then
        continue
    fi

    apt-get install -y -qq --no-install-recommends ca-certificates curl > /dev/null
    . /etc/os-release
    if curl -fsSIo /dev/null "https://packages.sury.org/php/dists/${VERSION_CODENAME}/Release"; then
        curl -fsSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb
        dpkg -i /tmp/debsuryorg-archive-keyring.deb > /dev/null
        echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ ${VERSION_CODENAME} main" \
            > /etc/apt/sources.list.d/sury-php.list
        apt-get update -qq
    fi
    break
done
