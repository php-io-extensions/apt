#!/bin/sh
# Checks the installed packages: run.sh <major.minor> <full version>
set -eu

PHP_SERIES="$1"
VERSION="$2"
PHP="php${PHP_SERIES}-zts"

"$PHP" -v
"$PHP" --ini

EXPECTED="$VERSION" "$PHP" -r '
    $failures = [];
    PHP_VERSION === getenv("EXPECTED") || $failures[] = "version is " . PHP_VERSION;
    PHP_ZTS || $failures[] = "not thread safe";
    php_ini_loaded_file() !== false || $failures[] = "php.ini is not loaded";
    foreach (explode(" ", "bcmath curl dom exif ffi gd gmp intl mbstring mysqli openssl pcntl pdo_mysql pdo_pgsql pdo_sqlite posix readline sockets sodium sqlite3 tokenizer xsl Zend\0OPcache zip zlib") as $name) {
        $name = strtr($name, "\0", " ");
        extension_loaded($name) || $failures[] = "missing $name";
    }
    if ($failures) { fwrite(STDERR, implode(PHP_EOL, $failures) . PHP_EOL); exit(1); }
    echo "extensions: ", implode(" ", get_loaded_extensions()), PHP_EOL;
'

# An extension built through the -dev package has to load
work="$(mktemp -d)"
cd "$work"
cat > config.m4 <<'EOF'
PHP_ARG_ENABLE([probe], [], [], [yes])
PHP_NEW_EXTENSION(probe, probe.c, $ext_shared)
EOF
cat > probe.c <<'EOF'
#include "php.h"
zend_module_entry probe_module_entry = { STANDARD_MODULE_HEADER, "probe", NULL, NULL, NULL, NULL, NULL, NULL, "1", STANDARD_MODULE_PROPERTIES };
ZEND_GET_MODULE(probe)
EOF
"phpize${PHP_SERIES}-zts" > /dev/null
./configure --with-php-config="/usr/bin/php-config${PHP_SERIES}-zts" > /dev/null
make > /dev/null
"$PHP" -d extension="$work/modules/probe.so" -r 'exit(extension_loaded("probe") ? 0 : 1);'
echo "An extension compiled against ${PHP}-dev loads."
