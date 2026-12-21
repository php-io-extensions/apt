<?php

declare(strict_types=1);

// Writes debian/ for the extension in the current folder from its composer.json:
// debian.php <package version> <build date> <php> [<php> ...], a php being 8.4 or 8.4-zts.
//
// Read from composer.json: php-ext (name, priority, the switch that turns the extension on, and whether it
// supports NTS and ZTS PHP), description, the ext-* entries of "require", which become package dependencies
// where a PHP does not have the extension compiled in, and extra.venusian.system.apt.build, the Debian
// packages the build needs. HOMEPAGE in the environment overrides the GitHub page named after composer.json's
// "name", for an extension whose package name is not its repository.

[, $version, $date] = $argv;

$composer = json_decode(file_get_contents('composer.json'), true, 512, JSON_THROW_ON_ERROR);
$extension = $composer['php-ext']['extension-name'];
$name = strtr($extension, '_', '-');
$priority = $composer['php-ext']['priority'] ?? 20;
$maintainer = 'Project Saturn Studios LLC <info@projectsaturnstudios.com>';
$homepage = getenv('HOMEPAGE') ?: "https://github.com/{$composer['name']}";

// A PHP the extension does not support gets no package. parallel, for one, refuses to build without ZTS.
$supportsNts = $composer['php-ext']['support-nts'] ?? true;
$supportsZts = $composer['php-ext']['support-zts'] ?? true;
$phps = array_values(array_filter(
    array_slice($argv, 3),
    fn (string $php): bool => str_ends_with($php, '-zts') ? $supportsZts : $supportsNts,
));
if ($phps === []) {
    fwrite(STDERR, "{$extension} supports none of the PHPs given: ".implode(', ', array_slice($argv, 3))."\n");
    exit(1);
}

// Only the switch named after the extension is given, the way PIE builds it when asked for nothing more.
// The others a composer.json lists are choices for a developer, such as parallel's sanitizer builds.
$options = array_map(
    fn (array $option): string => "--{$option['name']}",
    array_filter(
        $composer['php-ext']['configure-options'] ?? [],
        fn (array $option): bool => ! $option['needs-value']
            && in_array($option['name'], ["enable-{$extension}", "with-{$extension}", "enable-{$name}", "with-{$name}"], true),
    ),
);

$required = [];
foreach (array_keys($composer['require'] ?? []) as $requirement) {
    if (str_starts_with($requirement, 'ext-')) {
        $required[] = strtr(strtolower(substr($requirement, 4)), '_', '-');
    }
}

$buildDepends = $composer['extra']['venusian']['system']['apt']['build'] ?? [];
// Plugins loaded at run time are invisible to dpkg-shlibdeps.
$runtime = $composer['extra']['venusian']['system']['apt']['runtime'] ?? [];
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
Homepage: {$homepage}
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
    $depends = implode(', ', ['${misc:Depends}', '${php:Depends}', '${shlibs:Depends}', ...$runtime, ...array_map(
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
file_put_contents('debian/changelog', "php-{$name} ({$version}) stable; urgency=medium\n\n  * See {$homepage}/releases\n\n -- {$maintainer}  {$date}\n");
file_put_contents('debian/source/format', "3.0 (native)\n");
copy('LICENSE', 'debian/copyright');
