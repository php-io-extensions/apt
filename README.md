# php-io-extensions apt repository

Builds the php-io-extensions as Debian packages and publishes them as one signed apt repository, so a
user can run:

```bash
sudo apt install php8.4-epoll        # for the distribution's PHP 8.4
sudo apt install php8.4-zts-epoll    # for the thread-safe PHP 8.4 this repository also ships
```

## What is in the repository

Each extension, for each PHP version and each CPU, becomes two packages:

| Package | Installs into | Built against |
|---|---|---|
| `php8.4-<ext>` | the distribution's PHP 8.4 (`/usr/lib/php/20240924/`) | Debian's `php8.4-dev` |
| `php8.4-zts-<ext>` | the thread-safe PHP 8.4 (`/opt/php8.4-zts/`) | `php8.4-zts-dev` from this repository |

Debian has no thread-safe PHP, so the repository ships one: `php8.4-zts`, with `php8.4-zts-dev` for
building extensions against it. It installs beside the distribution's PHP without replacing it, runs as
`php8.4-zts`, and reads its settings from `/etc/php-zts/8.4/`.

An extension package depends on the PHP *series*, not a patch release: `php8.4-epoll` needs
`phpapi-20240924`, which every PHP 8.4.x provides. A new PHP patch release never requires rebuilding an
extension.

CPUs: `amd64` (PCs), `arm64` (Raspberry Pi 4/5, Jetson), `armhf` (32-bit ARM, such as the Luckfox
panel). Distribution: Debian 13 (`trixie`).

## Layout

| Path | What it is |
|---|---|
| `php-zts/` | Builds `php<series>-zts` and `-dev`. `versions` names the PHP release and its checksum for each series |
| `extensions/` | Builds any extension's two packages from the `composer.json` it already has for PIE |
| `repo/build.sh` | Turns everything in `dist/` into a signed repository folder, `public/` |
| `repo/practice.sh` | Serves `public/` and installs packages from it on all three CPUs |
| `dist/<distro>/` | Built packages. Not in git: rebuildable, but PHP takes a while |
| `public/` | The repository folder that gets hosted. Not in git |

Every build runs in Docker containers on a Linux machine, by default the Docker connection named
`gamingpc`. Set `DOCKER_CONTEXT_NAME` to use another. An `arm64` machine builds `arm64` natively, which is
several times faster than emulating it: a native `arm64` PHP took 11 minutes, an emulated one over 28.

Build `arm64` and `armhf` on an `arm64` machine whose CPU also runs 32-bit ARM code (the Jetson Orin does),
not under emulation. Besides the speed, the emulator on an x86 machine does not implement every system
call: under it, `epoll_pwait2` answered "function not implemented" and epoll's tests failed, while the
same packages passed on the Jetson.

Each build installs what it built in a second, clean Debian and tests it there. The packages are only
written to `dist/` if that passes. For an extension, the test is the extension's own Pest suite, run on
both PHPs.

## Releasing an extension

For each CPU, once the extension's version is committed in its repository (a sibling folder of this one):

```bash
./extensions/build.sh epoll 8.4 amd64
./extensions/build.sh epoll 8.4 arm64
./extensions/build.sh epoll 8.4 armhf
```

An optional fourth argument builds a tag or commit instead of `HEAD`: `./extensions/build.sh epoll 8.4 amd64 v0.12.0`.
The package version is read from the extension's `PHP_*_VERSION` header define.

Then rebuild the repository, check it, and publish `public/`:

```bash
./repo/build.sh path/to/secret-key.asc
./repo/practice.sh trixie php8.4-epoll php8.4-zts-epoll
```

`practice.sh` exits non-zero if any package fails to install or load on any CPU.

### What an extension needs

`extensions/` reads the extension's `composer.json`: `php-ext.extension-name`, `php-ext.priority`, the
configure options that take no value, and `description`. It reads the version from the `#define
PHP_<NAME>_VERSION` in a header. The Pest suite in `tests/` must pass in a clean Debian.

An extension that links a system library (cairo, gtk, ffmpeg …) also needs that library's `-dev` package
in the build container and its runtime package in the test container. The build fails at `configure` until
they are listed.

## Adding a PHP version

Add a line to `php-zts/versions` (series, release, SHA-256 of the `.tar.xz` from php.net), build the
thread-safe PHP once per CPU, then build each extension for that series:

```bash
./php-zts/build.sh 8.5 amd64
./extensions/build.sh epoll 8.5 amd64
```

The same command rebuilds `php8.4-zts` on a newer 8.4 release after its line in `versions` changes.
Extensions are not rebuilt for that.

## The signing key

apt trusts the repository only if its lists are signed by the key the user installed. `repo/build.sh`
takes the secret key as an ASCII-armoured file (`gpg --export-secret-keys --armor <id>`) and passes it to
the container on stdin; it is not written anywhere else. Run without a key, it makes a throwaway one for
that run, which is what practice runs use.

The public half is written to `public/key.gpg`. Users install it once.

## What a user does

```bash
sudo install -d /etc/apt/keyrings
curl -fsSL https://<host>/key.gpg | sudo tee /etc/apt/keyrings/php-io-extensions.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/php-io-extensions.gpg] https://<host> trixie main" \
    | sudo tee /etc/apt/sources.list.d/php-io-extensions.list
sudo apt update
sudo apt install php8.4-epoll
```

After that, new versions arrive with `apt upgrade`.
