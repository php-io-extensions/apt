<div align="center" id="header">

<h1>php-io-extensions/apt</h1>

<h3>The php-io-extensions as signed <code>apt</code> packages for Debian and Ubuntu</h3>

[![Releases](https://img.shields.io/badge/releases-Debian_13_|_Ubuntu_24.04_|_Ubuntu_26.04-a80030?style=flat-square&logo=debian&logoColor=white)](releases)
[![CPUs](https://img.shields.io/badge/CPUs-amd64_|_arm64_|_armhf-blue?style=flat-square)](#what-is-published)
[![PHP](https://img.shields.io/badge/PHP-8.4_|_8.5_|_8.6-777bb4?style=flat-square&logo=php&logoColor=white)](php-zts/versions)
[![Extensions](https://img.shields.io/badge/extensions-28_published-2ea44f?style=flat-square)](#what-is-published)
</div>

Every php-io-extension is a C extension. [PIE](https://github.com/php/pie) installs one by compiling it on the machine it will run on, which means a compiler, the PHP headers and the library's development files on every machine, and another build for every update.

This repository does that work once, ahead of time. Each extension is compiled for every supported release, CPU and PHP, installed into a clean system, and put through its own test suite there. What passes is signed and published, so a machine needs one line:

```bash
sudo apt install php8.4-[extension]
```

The module arrives built, with its `.ini` in place and enabled, and `apt upgrade` brings new versions.

The repository also ships a **thread-safe PHP**. Debian, Ubuntu and packages.sury.org package no ZTS build, and extensions such as `parallel` need one. `php8.4-zts`, `php8.5-zts` and `php8.6-zts` are built here and install beside the system PHP without replacing it. All listed extensions except `parallel` are published for both. `parallel` requires ZTS.

## What is published

| Extension | Version | Packages | What it is | Used for |
|---|---|---|---|---|
| [epoll](https://github.com/php-io-extensions/epoll) | 0.12.1 | `php8.x-epoll`, `php8.x-zts-epoll` | Linux `epoll(7)` bindings as global PHP functions | Event loops |
| [multicurl](https://github.com/php-io-extensions/multicurl) | 0.12.0 | `php8.x-multicurl`, `php8.x-zts-multicurl` | libcurl's multi socket API bound 1:1 into PHP on top of ext-curl handles | Networking, event loops |
| [posi](https://github.com/php-io-extensions/posi) | 0.12.1 | `php8.x-posi`, `php8.x-zts-posi` | POSIX descriptors, paths, processes and termios, with native buffers for `ioctl()` structs | System, hardware |
| [chardev](https://github.com/php-io-extensions/chardev) | 0.12.0 | `php8.x-chardev`, `php8.x-zts-chardev` | Linux character device requests that have no library, bound 1:1: spidev, i2c-dev, fbdev, dma-heap and dma-buf | Hardware |
| [gpiod](https://github.com/php-io-extensions/gpiod) | 0.12.0 | `php8.x-gpiod`, `php8.x-zts-gpiod` | libgpiod 2.2 bound 1:1 and compiled in: GPIO lines, their settings and edge events | Hardware |
| [ftdi](https://github.com/php-io-extensions/ftdi) | 0.12.0 | `php8.x-ftdi`, `php8.x-zts-ftdi` | libftdi1 bound into PHP: FTDI USB devices, MPSSE, async transfers and EEPROM | Hardware |
| [glslang](https://github.com/php-io-extensions/glslang) | 0.12.1 | `php8.x-glslang`, `php8.x-zts-glslang` | glslang's C API bound 1:1 and compiled in: GLSL and HLSL compiled to SPIR-V | Shaders, GPU |
| [drm](https://github.com/php-io-extensions/drm) | 0.12.0 | `php8.x-drm`, `php8.x-zts-drm` | libdrm's mode setting bound 1:1: connectors, modes, dumb buffers and framebuffers | Displays, hardware |
| [evdev](https://github.com/php-io-extensions/evdev) | 0.12.0 | `php8.x-evdev`, `php8.x-zts-evdev` | libevdev bound 1:1: Linux evdev devices and uinput | Input, hardware |
| [blend2d](https://github.com/php-io-extensions/blend2d) | 0.12.1 | `php8.x-blend2d`, `php8.x-zts-blend2d` | Blend2D 0.22.0's C API bound 1:1 and compiled in: a 2D vector engine with JIT-compiled pipelines, text, image codecs and multi-threaded rendering | 2D graphics |
| [freetype](https://github.com/php-io-extensions/freetype) | 0.12.0 | `php8.x-freetype`, `php8.x-zts-freetype` | FreeType 2 bound 1:1: faces, sizes, SFNT tables, glyph loading and rendering | Fonts and text |
| [fontconfig](https://github.com/php-io-extensions/fontconfig) | 0.12.1 | `php8.x-fontconfig`, `php8.x-zts-fontconfig` | fontconfig bound 1:1: configuration, patterns, matching, sorting, listing, charsets, langsets and caches, and the fcfreetype calls when ext-freetype is loaded | Fonts and text |
| [pango](https://github.com/php-io-extensions/pango) | 0.12.0 | `php8.x-pango`, `php8.x-zts-pango` | Pango bindings for font selection, text layout, glyphs and drawing with PangoCairo | Fonts and text |
| [pixman](https://github.com/php-io-extensions/pixman) | 0.12.0 | `php8.x-pixman`, `php8.x-zts-pixman` | pixman (0.42.2 or newer) bound 1:1, the pixel-manipulation library under cairo | 2D graphics |
| [cairo](https://github.com/php-io-extensions/cairo) | 0.12.0 | `php8.x-cairo`, `php8.x-zts-cairo` | cairo (1.18.0 or newer) bound 1:1 | 2D graphics |
| [lvgl](https://github.com/php-io-extensions/lvgl) | 0.12.1 | `php8.x-lvgl`, `php8.x-zts-lvgl` | LVGL 9.6.0 bound 1:1 and compiled in: displays with caller-owned buffers, the software renderer's draw calls, vector graphics and the canvas widget | UI, 2D graphics |
| [gtk](https://github.com/php-io-extensions/gtk) | 0.12.1 | `php8.x-gtk`, `php8.x-zts-gtk` | GTK 4 and the GLib main loop it runs on, bound 1:1 as functions and classes named after their C counterparts | UI, windowing |
| [qt](https://github.com/php-io-extensions/qt) | 0.12.2 | `php8.x-qt`, `php8.x-zts-qt` | Qt 6 bound 1:1 as classes named after their C++ counterparts, with Multimedia and WebEngine | UI, windowing, media |
| [glfw](https://github.com/php-io-extensions/glfw) | 0.12.0 | `php8.x-glfw`, `php8.x-zts-glfw` | GLFW 3.4 bound 1:1: monitors, windows, hints, callbacks, events, contexts, Vulkan surfaces and native handles. On noble it installs `libglfw3` 3.4 from this repository, newer than Ubuntu's | Windowing, input |
| [opengl](https://github.com/php-io-extensions/opengl) | 0.12.0 | `php8.x-opengl`, `php8.x-zts-opengl` | The OpenGL 4.1 core / OpenGL ES 3 calls both dialects share, bound 1:1, with EGL on Linux | GPU, 3D graphics |
| [vulkan](https://github.com/php-io-extensions/vulkan) | 0.12.0 | `php8.x-vulkan`, `php8.x-zts-vulkan` | Vulkan bound 1:1: devices, memory, pipelines, commands, swapchains and the Linux dmabuf export | GPU, 3D graphics |
| [spirv-cross](https://github.com/php-io-extensions/spirv-cross) | 0.12.0 | `php8.x-spirv-cross`, `php8.x-zts-spirv-cross` | SPIRV-Cross's C API bound 1:1: SPIR-V reflected and cross-compiled to MSL, GLSL and HLSL | Shaders, GPU |
| [gstreamer](https://github.com/php-io-extensions/gstreamer) | 0.12.0 | `php8.x-gstreamer`, `php8.x-zts-gstreamer` | GStreamer 1.24 bound 1:1: core, app, video, audio and pbutils. Installs the base and good plugins with it | Audio, video |
| [miniaudio](https://github.com/php-io-extensions/miniaudio) | 0.12.0 | `php8.x-miniaudio`, `php8.x-zts-miniaudio` | miniaudio 0.11.26 bound 1:1 and compiled in, over ALSA, PulseAudio and JACK | Audio |
| [box2d](https://github.com/php-io-extensions/box2d) | 0.12.0 | `php8.x-box2d`, `php8.x-zts-box2d` | Box2D 3.3.0 bound 1:1 and compiled in | Physics |
| [box3d](https://github.com/php-io-extensions/box3d) | 0.12.0 | `php8.x-box3d`, `php8.x-zts-box3d` | Box3D 0.2.0 bindings with the library compiled into the extension | Physics |
| [yuv](https://github.com/php-io-extensions/yuv) | 0.12.0 | `php8.x-yuv`, `php8.x-zts-yuv` | libyuv bound 1:1, plane pointers as integer addresses. On noble it installs `libyuv0` from this repository, newer than Ubuntu's | Video |
| [parallel](https://github.com/krakjoe/parallel) | 1.2.16 | `php8.x-zts-parallel` | Threads for PHP, by Joe Watkins. Built from its own repository, and for the thread-safe PHP only, which it requires | Concurrency |

All are out for every release, CPU and PHP series below, with the thread-safe PHP itself as `php8.x-zts` and `php8.x-zts-dev`.

### Sets

A set is one package that installs several extensions for one PHP, each enabled, the way `php8.x-common` does for the distribution's PHP:

| Set | For | Installs |
|---|---|---|
| `php8.x-zts-extended` | the thread-safe PHP | parallel, epoll, multicurl, posi |
| `php8.x-extended` | the system PHP | epoll, multicurl, posi. parallel does not load in a PHP without thread safety |

```bash
sudo apt install php8.4-zts-extended
```

A set depends on its extensions without pinning a version, so `apt upgrade` brings each one's new releases. What a set holds is written in [`sets/`](sets), one file per set.

| | |
|---|---|
| Releases | Debian 13 `trixie`, Ubuntu 24.04 `noble`, Ubuntu 26.04 `resolute` |
| CPUs | `amd64`, `arm64`, `armhf` (32-bit ARMv7) |
| PHP | 8.4, 8.5 and 8.6 |
| Extensions | The ones in the table above. Any php-io-extension that builds on Linux joins it by releasing through this repository, and an extension from elsewhere by a line in [`extensions/upstream`](extensions/upstream) |

Each extension becomes two packages for each PHP series, or one where it supports only one kind of PHP:

| Package | For | Module | Enabled by |
|---|---|---|---|
| `php8.4-<ext>` | the system PHP 8.4 | `/usr/lib/php/20240924/<ext>.so` | `/etc/php/8.4/mods-available/<ext>.ini`, switched on with `phpenmod` like the distribution's own extension packages |
| `php8.4-zts-<ext>` | the thread-safe PHP 8.4 | `/opt/php8.4-zts/lib/php/extensions/no-debug-zts-20240924/<ext>.so` | `/etc/php-zts/8.4/conf.d/<priority>-<ext>.ini` |

An underscore in an extension's name is a hyphen in its package name.

To see what a release carries right now, read its signed list:

```bash
curl -fsSL https://php-io-extensions.github.io/apt/dists/trixie/main/binary-amd64/Packages | awk '$1 == "Package:" { print $2 }' | sort -u
```

## Install

### 1. Add the repository

Once per machine. The codename is read from the system, and has to be one of the three above:

```bash
sudo install -d /etc/apt/keyrings
curl -fsSL https://php-io-extensions.github.io/apt/key.gpg | sudo tee /etc/apt/keyrings/php-io-extensions.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/php-io-extensions.gpg] https://php-io-extensions.github.io/apt $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/php-io-extensions.list
sudo apt update
```

The lists are signed with this key, and apt refuses them if the signature does not match:

```
17C7 A0B9 D4E9 D9CA BAF7  A14E 1E40 9BEE F421 158C   php-io-extensions <info@projectsaturnstudios.com>
```

A derivative that reports its own codename takes the codename of the release it is built on, written in place of the `$(...)`.

### 2. Choose the PHP

An extension is packaged once for each PHP that can load it, and the package's name says which one it is for.

**The thread-safe PHP from this repository**, `php8.4-zts`. There is nothing to prepare: installing an extension for it installs it as well. [What it is](#the-thread-safe-php) is described below.

**The system's PHP**, `php8.4`: the one the command line, FPM and Apache on the machine already run. Debian and Ubuntu each carry a single PHP series. The other two come from [packages.sury.org](https://packages.sury.org/php/), and that archive has to be on the machine before an extension for them can be installed:

| | PHP 8.4 | PHP 8.5 | PHP 8.6 |
|---|---|---|---|
| Debian 13 `trixie` | in Debian | add packages.sury.org | add packages.sury.org |
| Ubuntu 24.04 `noble` | add packages.sury.org | add packages.sury.org | add packages.sury.org |
| Ubuntu 26.04 `resolute` | add packages.sury.org | in Ubuntu | add packages.sury.org |

Where the table says to add it:

```bash
curl -fsSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb
sudo dpkg -i /tmp/debsuryorg-archive-keyring.deb
echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/sury-php.list
sudo apt update
```

On Ubuntu this takes the place of `ppa:ondrej/php`, which is frozen.

### 3. Install the extension

```bash
sudo apt install php8.4-zts-epoll    # for the thread-safe PHP
sudo apt install php8.4-epoll        # for the system's PHP
```

Either, or both on the same machine. The extension is loaded from the next run of that PHP:

```bash
php8.4-zts --ri epoll
php8.4 --ri epoll
```

### Versions and upgrades

A package version reads `0.12.1-1+deb13`: the extension's version, the packaging revision, and the release it was built for (`deb13`, `ubuntu24.04`, `ubuntu26.04`).

An extension package depends on a PHP *series*, not a patch release. `php8.4-epoll` needs `phpapi-20240924`, which every PHP 8.4.x provides, and `php8.4-zts-epoll` needs `phpapi-20240924-zts`, which every `php8.4-zts` provides. A PHP patch release never forces an extension to be reinstalled or rebuilt.

## The thread-safe PHP

```bash
sudo apt install php8.4-zts
php8.4-zts -v
```

| | |
|---|---|
| Runs as | `php8.4-zts` |
| Installed under | `/opt/php8.4-zts` |
| Settings | `/etc/php-zts/8.4/php.ini`, PHP's `php.ini-production`, and every `.ini` in `/etc/php-zts/8.4/conf.d/` |
| Is | the command line interpreter, built with `--enable-zts` from the php.net release named in [`php-zts/versions`](php-zts/versions) |
| Is not | FPM, CGI, an Apache module, phpdbg or PEAR |

It shares no file with the system PHP, so both can be installed, and several series of each.

Built with, beyond what PHP enables by default: bcmath, bz2, calendar, curl, exif, ffi, ftp, gd (FreeType, JPEG, WebP), gettext, gmp, intl, mbstring, mysqli, openssl, pcntl, pdo_mysql, pdo_pgsql, pgsql, readline, shmop, soap, sockets, sodium, sysvmsg, sysvsem, sysvshm, xsl, zip and zlib, with Argon2 password hashing and OPcache switched on. `php8.4-zts -m` prints the whole list. The set is fixed in [`php-zts/debian/rules.in`](php-zts/debian/rules.in).

### Building your own extension against it

`php8.4-zts-dev` holds the headers, with `phpize` and `php-config` under names that do not collide with the system's:

```bash
sudo apt install php8.4-zts-dev
phpize8.4-zts
./configure --with-php-config=/usr/bin/php-config8.4-zts
make
```

Every build of `php8.4-zts` compiles and loads an extension this way before its packages are exported.

## How a package gets here

1. A version tag is pushed in an extension's repository, which asks this repository to build that tag.
2. Nine build jobs run in parallel, one for each combination of release and CPU. `amd64` builds run on x86 machines; `arm64` and `armhf` run on `arm64` machines, `armhf` under an emulator only where the CPU does not run 32-bit ARM code itself.
3. Each job builds the PHP series in [`php-zts/versions`](php-zts/versions) in order. For each series it builds the extension in a clean image against thread-safe PHP and, when available, the system PHP.
4. For each series, the job installs the resulting packages in a second clean image, checks that the extension loads automatically and runs the extension’s test suite on each built variant. If a series fails, the job tries the remaining series before reporting failure. Each successful job uploads one artifact containing all its packages.
5. Only if every build passed, the new packages join the published ones, the lists are signed, the packages are installed once more from the signed repository itself, and the result is pushed.

A failure anywhere stops the release. Nothing of it is published.

## Releasing an extension

### What your repository has to hold

Nothing about an extension is kept in this repository. A build reads it from the extension's own files:

| Read from | Becomes |
|---|---|
| `#define PHP_<NAME>_VERSION "…"` in a header in the root folder | the package version. The tag's name is not used, so the header at that tag has to say the version being released |
| `composer.json`: `php-ext.extension-name` | the module's name, and the package name with `_` as `-` |
| `composer.json`: `php-ext.priority` | the order of the `.ini` file. 20 when absent |
| `composer.json`: `php-ext.configure-options` | the one named `enable-<extension>` or `with-<extension>`, if listed with `needs-value` false, is given to `./configure`. Any other option is left off, the way PIE builds an extension when asked for nothing more |
| `composer.json`: `php-ext.support-nts`, `php-ext.support-zts` | which of the two packages is built. Both when absent |
| `composer.json`: `name`, `description` | the package's homepage on GitHub and its description |
| `composer.json`: `require` entries named `ext-*` | dependencies. On the system PHP, `ext-curl` becomes `php8.4-curl` unless that PHP has curl compiled in. The thread-safe PHP is one package, so it has to have the extension compiled in, and the build stops if it does not |
| `composer.json`: `extra.venusian.system.apt.build` | the packages installed before the build, such as `libcurl4-openssl-dev` |
| `composer.json` field `extra.venusian.system.apt.runtime` | Additional packages installed with the extension, such as GStreamer plugins loaded dynamically. Linked libraries are detected automatically. |
| `composer.json`: `extra.venusian.system.apt.test` | the packages installed for the test suite alone, after each PHP has reported the extension loaded. Where they include `xvfb`, the suite runs under `xvfb-run`, for an extension whose tests open windows |
| `LICENSE` | the package's copyright file |
| `composer.json` entries in `require-dev` named `ext-*` | Missing test extensions come from the signed APT repository for each PHP variant. They stay out of the runtime dependencies. |
| `tests/`, and Pest in `require-dev` | the gate: `composer install`, then `vendor/bin/pest`, on both PHPs. Without Pest in `require-dev`, the `.phpt` files under `tests/` are the gate, run by PHP's own `run-tests.php` |

The libraries a module needs at run time are not declared anywhere. They are worked out from the built module and become dependencies of the package.

Three things follow from how the build runs:

- **Only committed files are built.** The source is a clone at the tag.
- **The suite runs on every series.** Its dependencies have to install on the newest PHP in [`php-zts/versions`](php-zts/versions) as well as the oldest.
- **The suite runs as root inside an image build.** There is no display, no device and no service to talk to.

### From a tag

Copy [`extensions/tag-workflow.yml`](extensions/tag-workflow.yml) to `.github/workflows/apt.yml` in the extension's repository, once. From then on, pushing a tag that starts with `v` builds and publishes that version:

```bash
git tag v0.12.1
git push origin v0.12.1
```

### From another repository

An extension that is not kept under php-io-extensions, such as parallel, has a line in [`extensions/upstream`](extensions/upstream): its name and its GitHub repository. Builds clone it from there, and its homepage is that repository.

It has no tag workflow of ours. Instead `upstream.yml` looks at each one's latest GitHub release once a day, and starts `extension.yml` for a version that is not published yet. A version whose build failed is not started again; the failed run says why.

### By hand

The same build, for any tag, branch or commit, started from the Actions tab or from a terminal:

```bash
gh workflow run extension.yml -R php-io-extensions/apt -f extension=multicurl -f ref=v0.12.0
gh workflow run extension.yml -R php-io-extensions/apt -f extension=multicurl -f ref=v0.12.0 -f releases="noble resolute"
```

`releases` narrows the run to the releases named. Left out, every release is built.

A package built again replaces the published file of the same name. Its version has not changed, so a machine that already installed it is not offered the new build. Releasing a fix means a new version of the extension.

## Working on this repository

### Layout

| Path | What it is |
|---|---|
| [`releases`](releases) | One line per distribution release: codename, the image it is built in, the tag that ends its package versions |
| [`php-zts/versions`](php-zts/versions) | One line per PHP series: series, the php.net release, the SHA-256 of its `.tar.xz` |
| `php-zts/` | Builds `php<series>-zts` and its `-dev` package, and tests them |
| `extensions/` | Builds any extension's two packages and runs its suite against them |
| [`sets`](sets) | One file per set: its version, and the extensions it installs for each kind of PHP |
| [`extensions/upstream`](extensions/upstream) | Extensions built from a repository outside php-io-extensions |
| `repo/build.sh` | Turns everything in `dist/` into one signed repository, with the set packages `repo/sets.sh` makes from it |
| `repo/fetch.sh` | Downloads published packages into `dist/`, each checked against the checksum in the signed list |
| `repo/practice.sh` | Serves a built repository and installs from it on each CPU, the way a user would |
| `.github/workflows/` | The same scripts on GitHub's machines |
| `dist/<release>/` | Built packages. Not in git |
| `public/` | The repository as it gets hosted, signed with the real key. Not in git |
| `practice/` | A repository signed with a throwaway key. Never published. Not in git |

### The workflows

| Workflow | Started by | Does |
|---|---|---|
| `extension.yml` | a tag in an extension's repository, or by hand | builds one extension for every release, series and CPU, then publishes |
| `php-zts.yml` | by hand, with a series | builds the thread-safe PHP of that series for every release and CPU, then publishes |
| `upstream.yml` | once a day, or by hand | starts `extension.yml` for each new release of an extension in `extensions/upstream` |
| `publish.yml` | the other two | adds the new packages to the ones on `gh-pages`, makes the sets, signs the lists, installs the new extension packages and every set from the result on `amd64`, pushes `gh-pages` |

Publishing runs one at a time, each run starting from what the one before it pushed.

An extension build does not compile PHP. It downloads the thread-safe PHP for its series, CPU and release from the published repository, so a series has to be published for a release before an extension can be built for it there.

Two secrets, set once:

| Secret | Where | What it is |
|---|---|---|
| `APT_SIGNING_KEY` | this repository | the whole secret key file, ASCII-armoured |
| `APT_DISPATCH_TOKEN` | the organization, available to the extension repositories | a fine-grained personal access token for `php-io-extensions/apt` with "Contents: read and write", which is what lets another repository start a workflow here |

The push to `gh-pages` needs no repository setting. The workflows ask for write access to this repository's contents themselves.

### Adding a PHP series, or a new patch release

Add or change the series' line in [`php-zts/versions`](php-zts/versions), then publish its thread-safe PHP:

```bash
gh workflow run php-zts.yml -R php-io-extensions/apt -f series=8.4
```

A new patch release ends there, because extensions depend on the series. A new series also needs every extension run through `extension.yml` once more, which builds it for all the series listed.

### Adding a distribution release

Add a line to [`releases`](releases). The codename is the one the image reports as `VERSION_CODENAME`, without a hyphen. The version tag has to be unlike the others, because a published file belongs to the release whose tag ends its version.

Then publish the thread-safe PHP for each series, and each extension, naming the new release so the published ones are left alone:

```bash
gh workflow run php-zts.yml -R php-io-extensions/apt -f series=8.4 -f releases=resolute
gh workflow run extension.yml -R php-io-extensions/apt -f extension=epoll -f ref=v0.12.1 -f releases=resolute
```

### Building on your own machine

The scripts need `bash`, `git`, `curl` and a Docker host that runs `linux/amd64`, `linux/arm64` and `linux/arm/v7` containers. Everything is built inside containers on that host.

| Variable | Read by | Meaning | When unset |
|---|---|---|---|
| `DOCKER_CONTEXT_NAME` | every script | the Docker context to build on. `php-zts/build.sh` and `extensions/build.sh` also use a buildx builder of the same name | `gamingpc` |
| `RELEASE` | `php-zts/build.sh`, `extensions/build.sh`, `repo/fetch.sh` | a codename from `releases` | `trixie` |
| `EXTENSION_SOURCE` | `extensions/build.sh` | the extension's repository | the folder named after the extension, beside this one |
| `APT_REPO_URL` | `repo/fetch.sh` | the published repository | `https://php-io-extensions.github.io/apt` |
| `REPO` | `repo/practice.sh` | `public` or `practice` | `public` |
| `PLATFORMS` | `repo/practice.sh` | the Docker platforms to install on | all three |

The thread-safe PHP, then an extension against it. The optional last argument is a tag or commit; `HEAD` when left out:

```bash
RELEASE=noble ./php-zts/build.sh 8.4 arm64
RELEASE=noble ./extensions/build.sh epoll 8.4 arm64 v0.12.1
```

Both write to `dist/<release>/`, and only when the build's tests passed. `extensions/build.sh` downloads the thread-safe PHP from the published repository when `dist/` does not hold it.

A repository is built from `dist/` and from nothing else: a package that is not there is not in the result. Before building one to publish, fetch what is already published. Files already in `dist/` are kept, so a fresh build wins over its published copy:

```bash
for release in $(awk '{ print $1 }' releases); do RELEASE=$release ./repo/fetch.sh; done
./repo/build.sh path/to/secret-key.asc
./repo/practice.sh trixie php8.4-epoll php8.4-zts-epoll
```

`practice.sh` exits non-zero if any package fails to install, or its PHP does not have the extension loaded, on any CPU. Given a set, such as `php8.4-zts-extended`, it checks every extension the set lists.

### Sets

A set is made by `repo/build.sh`, for each release and PHP series, from the packages in `dist/`, and only where every extension it lists is there for all three CPUs. A set that cannot be made is left out and the build says which packages it is missing. A set's version is the one in its file, with the release's tag: `1+deb13`. Raise it when a list changes.

The hosted site is the `gh-pages` branch: the contents of `public/` and an empty `.nojekyll`.

### The signing key

apt trusts the repository only if its lists are signed by the key the user installed. `repo/build.sh` takes the secret key as an ASCII-armoured file, from `gpg --export-secret-keys --armor <fingerprint>`, and passes it to the build container on stdin. It is written nowhere else. Nothing supplies a passphrase, so the key has none.

Run without a key, `repo/build.sh` makes a throwaway one for that run and writes to `practice/` instead of `public/`, so a practice repository cannot be mistaken for the one to publish. `REPO=practice ./repo/practice.sh trixie <package>...` installs from it.

The public half is written to `key.gpg` at the root of the repository, which is the file users install.
