<?php

declare(strict_types=1);

// Writes debian/ for the extension in the current folder from its composer.json:
// debian.php <package version> <build date> <php> [<php> ...], a php being 8.4 or 8.4-zts.
//
// Read from composer.json: php-ext (name, priority, configure options), description, the ext-* entries of
// "require", which become package dependencies where a PHP does not have the extension compiled in, and
// extra.venusian.system.apt.build, the Debian packages the build needs.

[, $version, $date] = $argv;
$phps = array_slice($argv, 3);

$composer = json_decode(file_get_contents('composer.json'), true, 512, JSON_THROW_ON_ERROR);
$extension = $composer['php-ext']['extension-name'];
$name = strtr($extension, '_', '-');
$priority = $composer['php-ext']['priority'] ?? 20;
$maintainer = 'Project Saturn Studios, LLC <info@projectsaturnstudios.com>';

$options = array_map(
    fn (array $option): string => "--{$option['name']}",
    array_filter($composer['php-ext']['configure-options'] ?? [], fn (array $option): bool => ! $option['needs-value'])
);

$required = [];
foreach (array_keys($composer['require'] ?? []) as $requirement) {
    if (str_starts_with($requirement, 'ext-')) {
        $required[] = strtr(strtolower(substr($requirement, 4)), '_', '-');
    }
}

$buildDepends = $composer['extra']['venusian']['system']['apt']['build'] ?? [];
$buildDependsLine = implode(', ', ['debhelper-compat (= 13)', 'dh-php', ...$buildDepends]);

// The extensions compiled into a PHP, as package name parts: "Zend OPcache" is zend-opcache
$compiledInto = static function (string $php): array {
    $modules = explode("\n", (string) shell_exec('php'.escapeshellarg($php).' -n -m'));

    return array_map(fn (string $module): string => strtr(strtolower(trim($module)), ' _', '--'), $modules);
};

$control = <<<CONTROL
Source: php-{$name}
Section: php
Priority: optional
Maintainer: {$maintainer}
Build-Depends: {$buildDependsLine}
Standards-Version: 4.7.2
Homepage: https://github.com/{$composer['name']}
Rules-Requires-Root: no

CONTROL;

@mkdir('debian/source', recursive: true);

foreach ($phps as $php) {
    $package = "php{$php}-{$name}";
    $zts = str_ends_with($php, '-zts');
    $label = $zts ? substr($php, 0, -4).', thread safe (ZTS)' : $php;

    // The distribution's PHP ships such an extension as php<series>-<ext>. The ZTS PHP is one package.
    $missing = array_values(array_diff($required, $compiledInto($php)));
    if ($zts && $missing !== []) {
        fwrite(STDERR, "php{$php} has no ".implode(', ', $missing).", which {$extension} requires\n");
        exit(1);
    }
    $depends = implode(', ', ['${misc:Depends}', '${php:Depends}', '${shlibs:Depends}', ...array_map(
        fn (string $requirement): string => "php{$php}-{$requirement}",
        $missing,
    )]);

    $control .= <<<CONTROL

    Package: {$package}
    Architecture: any
    Depends: {$depends}
    Description: {$composer['description']}, for PHP {$label}
     The {$extension} extension, compiled for PHP {$label} and enabled on install.

    CONTROL;

    if (! $zts) {
        // Read by dh_php, which registers the module with phpenmod
        file_put_contents("debian/{$package}.php", "mod debian/{$extension}.ini\n");
    }
}

file_put_contents('debian/control', $control);
file_put_contents("debian/{$extension}.ini", "; priority={$priority}\nextension={$extension}.so\n");
file_put_contents('debian/extension.mk', implode("\n", [
    "EXTENSION := {$extension}",
    "NAME := {$name}",
    "PRIORITY := {$priority}",
    'OPTIONS := '.implode(' ', $options),
    'PHPS := '.implode(' ', $phps),
    '',
]));
file_put_contents('debian/build-depends', implode(' ', $buildDepends)."\n");
file_put_contents('debian/changelog', "php-{$name} ({$version}) stable; urgency=medium\n\n  * See https://github.com/{$composer['name']}/releases\n\n -- {$maintainer}  {$date}\n");
file_put_contents('debian/source/format', "3.0 (native)\n");
copy('LICENSE', 'debian/copyright');
