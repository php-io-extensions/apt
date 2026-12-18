# Builds php<series>-zts and php<series>-zts-dev in a clean system, then installs them in a second clean
# one and compiles an extension against them. The packages are exported only if that passes.
ARG BASE_IMAGE=debian:trixie

FROM ${BASE_IMAGE} AS build
ARG PHP_SERIES PHP_VERSION PHP_SHA256 PACKAGE_VERSION BUILD_DATE
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends build-essential ca-certificates curl debhelper
WORKDIR /build
RUN curl -fsSLo php.tar.xz "https://www.php.net/distributions/php-${PHP_VERSION}.tar.xz" \
 && echo "${PHP_SHA256}  php.tar.xz" | sha256sum -c - \
 && mkdir src && tar xJf php.tar.xz -C src --strip-components=1
COPY debian src/debian
WORKDIR /build/src
RUN mkdir -p debian/source && echo '3.0 (native)' > debian/source/format \
 && for f in control rules copyright; do sed "s/@PHP_SERIES@/${PHP_SERIES}/g" "debian/$f.in" > "debian/$f" && rm "debian/$f.in"; done \
 && chmod +x debian/rules \
 && printf 'php%s-zts (%s) %s; urgency=medium\n\n  * PHP %s, thread safe.\n\n -- Project Saturn Studios LLC <info@projectsaturnstudios.com>  %s\n' \
      "${PHP_SERIES}" "${PACKAGE_VERSION}" stable "${PHP_VERSION}" "${BUILD_DATE}" > debian/changelog \
 && apt-get build-dep -y --no-install-recommends ./
RUN DEB_BUILD_OPTIONS="parallel=$(nproc) noautodbgsym" dpkg-buildpackage -b -us -uc
RUN mkdir /out && mv /build/*.deb /out/

FROM ${BASE_IMAGE} AS test
ARG PHP_SERIES PHP_VERSION
ENV DEBIAN_FRONTEND=noninteractive
COPY --from=build /out /out
COPY test /test
RUN apt-get update && apt-get install -y --no-install-recommends /out/*.deb \
 && sh /test/run.sh "${PHP_SERIES}" "${PHP_VERSION}" && touch /passed

FROM scratch AS packages
COPY --from=test /passed /.passed
COPY --from=build /out /
