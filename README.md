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
panel).

Releases, each a line of [`releases`](releases) (codename, the image it is built in, the tag that ends its
package versions):

| Release | Codename | Where its PHP comes from |
|---|---|---|
| Debian 13 | `trixie` | 8.4 from Debian; 8.5 and 8.6 from packages.sury.org |
| Ubuntu 24.04 | `noble` | 8.4, 8.5 and 8.6 from packages.sury.org |
| Ubuntu 26.04 | `resolute` | 8.5 from Ubuntu; 8.4 and 8.6 from packages.sury.org |

packages.sury.org serves Debian and Ubuntu. `ppa:ondrej/php`, where Ubuntu's used to come from, is frozen.

Every release has the thread-safe PHP and the `-zts` extension packages for every series. The NTS package
of an extension (`php8.5-<ext>`) exists where the release has that PHP, from itself or from the archive
named above, which a user then needs too.

Every script builds for `trixie` unless `RELEASE` names another: `RELEASE=noble ./extensions/build.sh epoll 8.5 amd64`.
A new release is a new line in `releases`, then the thread-safe PHP and each extension built for it.

## Layout

| Path | What it is |
|---|---|
| `php-zts/` | Builds `php<series>-zts` and `-dev`. `versions` names the PHP release and its checksum for each series |
| `extensions/` | Builds any extension's two packages from the `composer.json` it already has for PIE |
| `repo/build.sh` | Turns everything in `dist/` into a signed repository folder, `public/` |
| `repo/fetch.sh` | Downloads published packages into `dist/`, checked against the signed lists |
| `.github/workflows/` | The same steps on GitHub, started by a tag |
| `repo/practice.sh` | Serves `public/` and installs packages from it on all three CPUs |
| `dist/<distro>/` | Built packages. Not in git: rebuildable, but PHP takes a while |
| `public/` | The repository folder that gets hosted, signed with the real key. Not in git |
| `practice/` | A repository signed with a throwaway key, from `repo/build.sh` without a key. Never published. Not in git |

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

`extensions/` reads the extension's `composer.json`:

| Key | Becomes |
|---|---|
| `php-ext.extension-name`, `php-ext.priority` | the module and the name and order of its `.ini` file |
| `php-ext.configure-options` that take no value | the `./configure` switches |
| `description` | the package description |
| `require` entries named `ext-*` | dependencies: `php8.4-<ext>` on the distribution's PHP, where that extension is its own package. The thread-safe PHP has them compiled in; the build stops if it lacks one |
| `extra.venusian.system.apt.build` | the Debian packages installed for the build, such as `libcurl4-openssl-dev` |

The libraries a module needs at run time are worked out from the built module and become dependencies too.
The version comes from the `#define PHP_<NAME>_VERSION` in a header. The Pest suite in `tests/` must pass in
a clean Debian.

## Adding a PHP version

Add a line to `php-zts/versions` (series, release, SHA-256 of the `.tar.xz` from php.net), build the
thread-safe PHP once per CPU and release, then build each extension for that series:

```bash
./php-zts/build.sh 8.5 amd64
./extensions/build.sh epoll 8.5 amd64
```

The same command rebuilds `php8.4-zts` on a newer 8.4 release after its line in `versions` changes.
Extensions are not rebuilt for that.

## Releasing from a tag, on GitHub

Three workflows in `.github/workflows/` run the same scripts on GitHub's machines:

| Workflow | Started by | Does |
|---|---|---|
| `extension.yml` | a tag in an extension's repository, or by hand with an extension and a ref | builds that extension for every release, every series in `php-zts/versions` and every CPU, then publishes |
| `php-zts.yml` | by hand, with a series | builds the thread-safe PHP of that series for every release and CPU, then publishes |
| `publish.yml` | the other two | adds the new packages to the ones on `gh-pages`, signs the lists, installs the new extension packages from the result, pushes `gh-pages` |

Started by hand, both take a list of releases, such as `noble resolute`, and build only those; left empty
they build every release. A package built again replaces the published file of the same name, so name the
releases when the others are already published.

A build that fails its tests stops the release: nothing is published unless every release, series and CPU
passed.
Publishing runs one at a time, each run starting from what the one before it pushed.

The extension builds do not compile PHP. They download the thread-safe PHP for their series and CPU from the
published repository, so a series must be published for a release by `php-zts.yml` (or by hand) before an
extension can be built for it there.

`armhf` builds run on GitHub's `arm64` machines. Where the CPU does not run 32-bit ARM code itself, the
workflow installs an emulator first.

### Set up once

- **`APT_SIGNING_KEY`**, a secret on this repository: the whole contents of the secret key file.
- **`APT_DISPATCH_TOKEN`**, an organization secret available to the extension repositories: a fine-grained
  personal access token for `php-io-extensions/apt` with "Contents: read and write", which is what lets
  another repository start a workflow here.

The push to `gh-pages` needs no repository setting: the workflows ask for write access to this repository's
contents themselves.

### Per extension

Copy `extensions/tag-workflow.yml` to `.github/workflows/apt.yml` in the extension's repository. From then
on, pushing a tag such as `v0.12.1` there builds and publishes that version.

Nothing about an extension is kept in this repository: what its build needs is read from its own
`composer.json` (see "What an extension needs").

## The signing key

apt trusts the repository only if its lists are signed by the key the user installed. `repo/build.sh`
takes the secret key as an ASCII-armoured file (`gpg --export-secret-keys --armor <id>`) and passes it to
the container on stdin; it is not written anywhere else. Run without a key, it makes a throwaway one for
that run and writes to `practice/` instead of `public/`, so a practice repository cannot be mistaken for the
one to publish. `REPO=practice ./repo/practice.sh trixie <package>...` installs from it.

The public half is written to `public/key.gpg`. Users install it once.

## What a user does

With the codename of their system in place of `trixie`: `noble` on Ubuntu 24.04, `resolute` on Ubuntu 26.04.

```bash
sudo install -d /etc/apt/keyrings
curl -fsSL https://php-io-extensions.github.io/apt/key.gpg | sudo tee /etc/apt/keyrings/php-io-extensions.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/php-io-extensions.gpg] https://php-io-extensions.github.io/apt trixie main" \
    | sudo tee /etc/apt/sources.list.d/php-io-extensions.list
sudo apt update
sudo apt install php8.4-epoll
```

After that, new versions arrive with `apt upgrade`.
