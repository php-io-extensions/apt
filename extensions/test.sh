#!/bin/sh
# Runs the extension's own suite against the installed packages, on each PHP they were built for:
# test.sh <major.minor>
set -eu

PHP_SERIES="$1"
ZTS="php${PHP_SERIES}-zts"
PHPS="$ZTS"
if dpkg-query -W -f '${Package}\n' "php${PHP_SERIES}-*" 2> /dev/null | grep -qx "php${PHP_SERIES}-cli"; then
    PHPS="php${PHP_SERIES} $ZTS"
fi
EXTENSION="$("$ZTS" -r 'echo json_decode(file_get_contents("composer.json"), true)["php-ext"]["extension-name"];')"

# Enabled by the packages alone, before anything else is installed
for php in $PHPS; do
    echo "== $php"
    "$php" --ri "$EXTENSION"
done

apt-get install -y --no-install-recommends composer unzip > /dev/null
if [ "$PHPS" != "$ZTS" ]; then
    apt-get install -y --no-install-recommends "php${PHP_SERIES}-mbstring" "php${PHP_SERIES}-xml" "php${PHP_SERIES}-curl" > /dev/null
fi
"${PHPS%% *}" /usr/bin/composer install --no-interaction --no-progress --quiet

for php in $PHPS; do
    echo "== $php tests"
    "$php" -d memory_limit=512M vendor/bin/pest --ci --colors=never
done
