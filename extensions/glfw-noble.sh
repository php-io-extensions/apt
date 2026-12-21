#!/bin/sh
# Noble has GLFW 3.3. Rebuild the 3.4 library and matching headers from Ubuntu's
# Resolute source on Noble, keeping its symbols file and dlopen dependencies.
set -eu

mkdir /build/glfw3
cd /build/glfw3
apt-get install -y --no-install-recommends ca-certificates curl
for file in glfw3_3.4.orig.tar.gz glfw3_3.4-4.debian.tar.xz glfw3_3.4-4.dsc; do
    curl -fsSL --retry 4 -O "https://archive.ubuntu.com/ubuntu/pool/universe/g/glfw3/$file"
done
# dpkg-source checks both tarballs against the pinned source control file.
echo 'bd2b8ac19f8b65e335127f22148a0051054392d6d4c50c0c41086b9b0af1faa6  glfw3_3.4-4.dsc' | sha256sum -c -
dpkg-source -x glfw3_3.4-4.dsc src
cd src
apt-get build-dep -y --arch-only --no-install-recommends ./
sed -i '1s/(3.4-4)/(3.4-4~1+ubuntu24.04)/' debian/changelog
DEB_BUILD_OPTIONS=noautodbgsym dpkg-buildpackage -B -us -uc
cd ..
apt-get install -y --no-install-recommends ./libglfw3_*.deb ./libglfw3-dev_*.deb
mv libglfw3_*.deb libglfw3-dev_*.deb /build/
