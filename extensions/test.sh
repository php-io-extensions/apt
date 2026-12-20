#!/bin/sh
# Runs the extension's own suite against the installed packages, on each PHP they were built for:
# test.sh <major.minor>
# A suite is Pest when composer.json requires it for development, and otherwise the .phpt files under tests/,
# run by the run-tests.php that php<major.minor>-zts-dev carries, taken from /zts/ without installing it.
# The packages composer.json lists in extra.venusian.system.apt.test are installed for the suite alone; where they
# bring xvfb-run, the suite runs under it, for an extension whose tests open windows.
set -eu

PHP_SERIES="$1"
ZTS="php${PHP_SERIES}-zts"
PHPS="$ZTS"
if dpkg-query -W -f '${Package}\n' "php${PHP_SERIES}-*" 2> /dev/null | grep -qx "php${PHP_SERIES}-cli"; then
    PHPS="php${PHP_SERIES} $ZTS"
fi
EXTENSION="$("$ZTS" -r 'echo json_decode(file_get_contents("composer.json"), true)["php-ext"]["extension-name"];')"
PEST="$("$ZTS" -r 'echo isset(json_decode(file_get_contents("composer.json"), true)["require-dev"]["pestphp/pest"]) ? "yes" : "no";')"

# Enabled by the packages alone, before anything else is installed
for php in $PHPS; do
    echo "== $php"
    "$php" --ri "$EXTENSION"
done

TEST_DEPENDS="$("$ZTS" -r 'echo implode(" ", json_decode(file_get_contents("composer.json"), true)["extra"]["venusian"]["system"]["apt"]["test"] ?? []);')"
if [ -n "$TEST_DEPENDS" ]; then
    # shellcheck disable=SC2086 # one package per word
    apt-get install -y --no-install-recommends $TEST_DEPENDS > /dev/null
fi
DISPLAY_RUN=""
if command -v xvfb-run > /dev/null; then
    DISPLAY_RUN="xvfb-run -a"
fi

if [ "$PEST" = no ]; then
    find tests -name '*.phpt' | grep -q . || { echo "$EXTENSION has neither a Pest suite nor .phpt tests" >&2; exit 1; }
    mkdir /tmp/zts-dev
    dpkg-deb -x "$(ls "/zts/${ZTS}-dev_"*.deb)" /tmp/zts-dev
    RUN_TESTS="$(find /tmp/zts-dev -name run-tests.php)"
    for php in $PHPS; do
        echo "== $php tests"
        # -P runs each test on this PHP, with the extension loaded from its .ini as a user's PHP has it
        NO_INTERACTION=1 $DISPLAY_RUN "$php" -d memory_limit=512M "$RUN_TESTS" -P -q --show-diff tests
    done
    exit 0
fi

apt-get install -y --no-install-recommends composer unzip > /dev/null
if [ "$PHPS" != "$ZTS" ]; then
    apt-get install -y --no-install-recommends "php${PHP_SERIES}-mbstring" "php${PHP_SERIES}-xml" "php${PHP_SERIES}-curl" > /dev/null
fi
"${PHPS%% *}" /usr/bin/composer install --no-interaction --no-progress --quiet

for php in $PHPS; do
    echo "== $php tests"
    $DISPLAY_RUN "$php" -d memory_limit=512M vendor/bin/pest --ci --colors=never
done
