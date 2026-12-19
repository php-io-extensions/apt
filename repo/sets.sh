#!/bin/bash
# Runs inside build.sh's container: sets.sh <release>... with /sets/, /releases and /versions copied in.
# For each set in /sets/, each release and each PHP series in /versions, writes php<series>-<set> and
# php<series>-zts-<set> into /debs-<release>/: packages with no files that depend on the set's extensions.
# A set package is made only where every extension it lists is in /debs-<release>/ for every CPU, so it is
# never published uninstallable; a set that is skipped says which packages it is missing, and is left out.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

ARCHES="amd64 arm64 armhf"
MAINTAINER="Project Saturn Studios LLC <info@projectsaturnstudios.com>"
# Fixed, so a set built again from the same lists is the same file
export SOURCE_DATE_EPOCH=0

field() { awk -v key="$1" '$1 == key { $1 = ""; sub(/^ /, ""); print; exit }' "$2"; }

# "parallel epoll posi" as "parallel, epoll and posi"
listed() {
    local -a words=($1)
    local count=${#words[@]}
    if [ "$count" -eq 1 ]; then
        echo "${words[0]}"
    else
        echo "$(IFS=,; echo "${words[*]:0:count-1}" | sed 's/,/, /g') and ${words[count-1]}"
    fi
}

for release in "$@"; do
    tag="$(awk -v release="$release" '$1 == release { print $3 }' /releases)"
    [ -n "$tag" ] || { echo "$release is not listed in releases" >&2; exit 1; }

    for file in /sets/*; do
        set="$(basename "$file")"
        version="$(field version "$file")"
        summary="$(field summary "$file")"

        while read -r series _; do
            for flavour in nts zts; do
                members="$(field "$flavour" "$file")"
                [ -n "$members" ] || continue
                if [ "$flavour" = zts ]; then
                    php="php${series}-zts"
                    label="PHP ${series}, thread safe (ZTS)"
                else
                    php="php${series}"
                    label="PHP ${series}"
                fi
                package="${php}-${set}"
                # A set fetched from the published repository is made again here, at the version /sets gives
                rm -f "/debs-${release}/${package}_"*_all.deb

                depends=()
                missing=()
                for extension in $members; do
                    name="${php}-${extension//_/-}"
                    depends+=("$name")
                    for arch in $ARCHES; do
                        compgen -G "/debs-${release}/${name}_*_${arch}.deb" > /dev/null || missing+=("${name}:${arch}")
                    done
                done
                if [ "${#missing[@]}" -gt 0 ]; then
                    echo "${package} for ${release} is not made: ${missing[*]} not built"
                    continue
                fi

                root="$(mktemp -d)"
                mkdir -p "$root/DEBIAN" "$root/usr/share/doc/$package"
                cat > "$root/DEBIAN/control" <<EOF
Package: ${package}
Version: ${version}+${tag}
Architecture: all
Maintainer: ${MAINTAINER}
Section: php
Priority: optional
Depends: $(IFS=,; echo "${depends[*]}" | sed 's/,/, /g')
Homepage: https://github.com/php-io-extensions/apt
Description: ${summary}, for ${label}
 Installs $(listed "$members") for ${label}, each enabled.
EOF
                printf 'The %s set of php-io-extensions. Each extension carries its own licence.\n' "$set" \
                    > "$root/usr/share/doc/$package/copyright"
                find "$root" -exec touch -h -d @0 {} +
                dpkg-deb --root-owner-group -Zxz --build "$root" "/debs-${release}/${package}_${version}+${tag}_all.deb" > /dev/null
                rm -rf "$root"
                echo "${package} ${version}+${tag} for ${release}: $(listed "$members")"
            done
        done < /versions
    done
done
