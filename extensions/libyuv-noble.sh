#!/bin/sh
# Noble has libyuv 1883. Build Trixie's 1904 as separate system packages.
set -eu
mkdir /build/libyuv
cd /build/libyuv
apt-get install -y --no-install-recommends ca-certificates curl
for file in libyuv_0.0.1904.20250204.orig.tar.xz libyuv_0.0.1904.20250204-1.debian.tar.xz libyuv_0.0.1904.20250204-1.dsc; do
    curl -fsSL --retry 4 -O "https://deb.debian.org/debian/pool/main/liby/libyuv/$file"
done
# dpkg-source checks the two tarballs against the pinned .dsc.
echo '63cc16597d2c4bba626e7cc8a45a29c39df8a2c9f6e2e7801926b600e507a593  libyuv_0.0.1904.20250204-1.dsc' | sha256sum -c -
dpkg-source -x libyuv_0.0.1904.20250204-1.dsc src
cd src
apt-get build-dep -y --arch-only --no-install-recommends ./
sed -i '1s/20250204-1)/20250204-1~1+ubuntu24.04)/' debian/changelog
DEB_BUILD_OPTIONS=noautodbgsym dpkg-buildpackage -B -us -uc
cd ..
apt-get install -y --no-install-recommends ./libyuv0_*.deb ./libyuv-dev_*.deb
mv libyuv0_*.deb libyuv-dev_*.deb /build/
