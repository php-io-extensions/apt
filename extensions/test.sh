#!/bin/sh
# Runs the extension's own suite against the installed packages, on both PHPs: test.sh <major.minor>
set -eu

PHP_SERIES="$1"
EXTENSION="$("php${PHP_SERIES}" -r 'echo json_decode(file_get_contents("composer.json"), true)["php-ext"]["extension-name"];')"

# Enabled by the packages alone, before anything else is installed
for php in "php${PHP_SERIES}" "php${PHP_SERIES}-zts"; do
    echo "== $php"
    "$php" --ri "$EXTENSION"
done

apt-get install -y --no-install-recommends composer unzip "php${PHP_SERIES}-mbstring" "php${PHP_SERIES}-xml" "php${PHP_SERIES}-curl" > /dev/null
"php${PHP_SERIES}" /usr/bin/composer install --no-interaction --no-progress --quiet

for php in "php${PHP_SERIES}" "php${PHP_SERIES}-zts"; do
    echo "== $php tests"
    "$php" -d memory_limit=512M vendor/bin/pest --ci --colors=never
done
