#!/bin/sh
# Makes php<series> installable here where it can be: php-source.sh <major.minor>...
# A series the release does not carry comes from the archive its users get it from: packages.sury.org on
# Debian, and ppa:ondrej/php on Ubuntu for the releases that archive is built for. Where neither has the
# series, this leaves the system as it is and php<series> stays uninstallable.
set -eu
export DEBIAN_FRONTEND=noninteractive

apt-get update -qq
for series in "$@"; do
    if [ -n "$(apt-cache search --names-only "^php${series}-cli\$")" ]; then
        continue
    fi

    apt-get install -y -qq --no-install-recommends ca-certificates curl > /dev/null
    . /etc/os-release
    case "$ID" in
        debian)
            curl -fsSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb
            dpkg -i /tmp/debsuryorg-archive-keyring.deb > /dev/null
            echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ ${VERSION_CODENAME} main" \
                > /etc/apt/sources.list.d/sury-php.list
            ;;
        ubuntu)
            if curl -fsSIo /dev/null "https://ppa.launchpadcontent.net/ondrej/php/ubuntu/dists/${VERSION_CODENAME}/Release"; then
                apt-get install -y -qq --no-install-recommends software-properties-common gnupg > /dev/null
                add-apt-repository -y -n ppa:ondrej/php > /dev/null
            fi
            ;;
    esac
    apt-get update -qq
    break
done
