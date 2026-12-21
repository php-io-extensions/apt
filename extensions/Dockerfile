# Builds an extension's packages, NTS against the distribution's PHP and ZTS against php-zts, then installs
# them in a second clean system and runs the extension's test suite. Exported only if that passes.
# Where neither the release nor the PHP archive its users add carries that PHP series, only ZTS is built.
# debian.php also leaves out the PHP an extension's composer.json says it does not support.
#
# Contexts: the default one is this folder, "source" is the extension, "zts" holds the php-zts packages.
ARG BASE_IMAGE=debian:trixie

FROM ${BASE_IMAGE} AS build
ARG PHP_SERIES PACKAGE_VERSION BUILD_DATE HOMEPAGE
ENV DEBIAN_FRONTEND=noninteractive
COPY --from=zts php${PHP_SERIES}-zts*.deb /zts/
COPY php-source.sh /php-source.sh
# /nts holds the series when the distribution's PHP of that series can be installed here, and is empty when not
RUN sh /php-source.sh "${PHP_SERIES}" \
 && if [ -n "$(apt-cache search --names-only "^php${PHP_SERIES}-dev\$")" ]; then echo "${PHP_SERIES}" > /nts; else : > /nts; fi \
 && apt-get install -y --no-install-recommends build-essential debhelper dh-php /zts/*.deb \
      $(sed 's/.*/php&-cli php&-dev/' /nts)
COPY --from=source . /build/src
WORKDIR /build/src
COPY debian.php /build/
COPY rules debian/rules
RUN HOMEPAGE="${HOMEPAGE}" "php${PHP_SERIES}-zts" /build/debian.php "${PACKAGE_VERSION}" "${BUILD_DATE}" $(cat /nts) "${PHP_SERIES}-zts" \
 && chmod +x debian/rules
# The Debian packages the extension's composer.json lists for its build, if any
COPY glfw-noble.sh /build/
RUN if grep -qw libglfw3-dev debian/build-depends && grep -qx VERSION_CODENAME=noble /etc/os-release; then sh /build/glfw-noble.sh; fi
COPY libyuv-noble.sh /build/
RUN if grep -qw libyuv-dev debian/build-depends && grep -qx VERSION_CODENAME=noble /etc/os-release; then sh /build/libyuv-noble.sh; fi
RUN xargs -r apt-get install -y --no-install-recommends < debian/build-depends
# Noble's loader is sufficient, but its headers predate Vulkan 1.4.309.
RUN if grep -qw libvulkan-dev debian/build-depends && grep -qx VERSION_CODENAME=noble /etc/os-release; then \
      apt-get install -y --no-install-recommends ca-certificates curl && \
      curl -fsSL --retry 4 https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/v1.4.309.tar.gz -o /tmp/vulkan.tar.gz && \
      echo '437925ada160d86ed763d29dcb9318c1bb0d024d7deaf77bc7c170b8eb6b6f10  /tmp/vulkan.tar.gz' | sha256sum -c - && \
      tar -xzf /tmp/vulkan.tar.gz -C /usr/local --strip-components=1 Vulkan-Headers-1.4.309/include; \
    fi
RUN DEB_BUILD_OPTIONS=noautodbgsym dpkg-buildpackage -b -us -uc
RUN mkdir /out && mv /build/*.deb /out/

FROM ${BASE_IMAGE} AS test
ARG PHP_SERIES
ENV DEBIAN_FRONTEND=noninteractive COMPOSER_ALLOW_SUPERUSER=1
# The -dev package is not installed: test.sh takes run-tests.php from it for a suite written as .phpt files
COPY --from=zts php${PHP_SERIES}-zts*.deb /zts/
COPY --from=build /out /out
COPY test.sh php-source.sh /
COPY --from=source . /src
WORKDIR /src
RUN sh /php-source.sh "${PHP_SERIES}" \
 && apt-get install -y --no-install-recommends "$(ls /zts/php${PHP_SERIES}-zts_*.deb)" /out/*.deb
RUN sh /test.sh "${PHP_SERIES}" && touch /passed

FROM scratch AS packages
COPY --from=test /passed /.passed
COPY --from=build /out /
