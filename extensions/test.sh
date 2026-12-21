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
# Install missing test extensions for the PHP variants under test, after checking the packages alone.
for php in $PHPS; do
    "$php" -r '
        $composer = json_decode(file_get_contents("composer.json"), true, 512, JSON_THROW_ON_ERROR);
        $loaded = array_map(fn ($name) => str_replace(" ", "-", strtolower($name)), get_loaded_extensions());
        foreach (array_keys($composer["require-dev"] ?? []) as $package) {
            if (!str_starts_with($package, "ext-")) continue;
            $name = substr($package, 4);
            if (!preg_match("/^[a-z0-9][a-z0-9._-]*$/D", $name)) {
                throw new InvalidArgumentException("Invalid extension requirement: $package");
            }
            if (!in_array($name, $loaded, true)) {
                echo $argv[1], "-", str_replace("_", "-", $name), PHP_EOL;
            }
        }
    ' "$php" >> /tmp/test-extensions
done
if [ -s /tmp/test-extensions ]; then
    apt-get install -y --no-install-recommends ca-certificates curl > /dev/null
    . /etc/os-release
    repo=https://php-io-extensions.github.io/apt
    key=/etc/apt/keyrings/php-io-extensions.gpg
    curl -fsSL --retry 4 "$repo/key.gpg" -o "$key"
    echo "deb [signed-by=$key] $repo $VERSION_CODENAME main" > /etc/apt/sources.list.d/php-io-extensions.list
    apt-get update -qq
    xargs apt-get install -y --no-install-recommends < /tmp/test-extensions
fi

set --
if command -v xvfb-run > /dev/null; then
    # Keep the server ready when a test closes and reopens its last X11 connection.
    set -- xvfb-run -a -s "-screen 0 1280x1024x24 -noreset"
fi

if [ "$PEST" = no ]; then
    find tests -name '*.phpt' | grep -q . || { echo "$EXTENSION has neither a Pest suite nor .phpt tests" >&2; exit 1; }
    mkdir /tmp/zts-dev
    dpkg-deb -x "$(ls "/zts/${ZTS}-dev_"*.deb)" /tmp/zts-dev
    RUN_TESTS="$(find /tmp/zts-dev -name run-tests.php)"
    for php in $PHPS; do
        echo "== $php tests"
        # -P runs each test on this PHP, with the extension loaded from its .ini as a user's PHP has it
        NO_INTERACTION=1 "$@" "$php" -d memory_limit=512M "$RUN_TESTS" -P -q --show-diff tests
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
    "$@" "$php" -d memory_limit=512M vendor/bin/pest --ci --colors=never
done
