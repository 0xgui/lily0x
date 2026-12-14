#!/bin/sh
set -eu

qmk_revision=8e2b8413b4b0c464da383def06d0269d85aa47cb
lufa_revision=d6df70b8b691390865878f2a3a66bf3da84fe138
qmk_tree=qmk_firmware-$qmk_revision
lufa_tree=lufa-$lufa_revision
destination=$1

mkdir -p "$(dirname "$destination")"
staging=$(mktemp -d "$(dirname "$destination")/qmk-prep.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
trap 'exit 1' HUP INT TERM
source_dir=$staging/source
mkdir -p "$source_dir/lib/lufa"

fetch_archive() {
    repository=$1
    revision=$2
    checksum=$3
    archive=$4
    curl -fsSL --retry 2 "https://codeload.github.com/qmk/$repository/tar.gz/$revision" -o "$archive"
    printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c -
}

fetch_archive qmk_firmware "$qmk_revision" \
    60f4e5b3682e7df5ab4b8533bb9455c671aaab396762cd6e6953be4bbd274fbf "$staging/qmk.tar.gz"
fetch_archive lufa "$lufa_revision" \
    d0927574f7a1927bf5e2aedacb8f5a4b6f92edbf65cda03bbad6e7c40a3b6959 "$staging/lufa.tar.gz"

tar -xf "$staging/qmk.tar.gz" -C "$source_dir" --strip-components=1 \
    --exclude="$qmk_tree/platforms/arm_atsam" \
    --exclude="$qmk_tree/platforms/chibios" \
    --exclude="$qmk_tree/platforms/test" \
    "$qmk_tree/Makefile" "$qmk_tree/paths.mk" \
    "$qmk_tree/requirements.txt" "$qmk_tree/requirements-dev.txt" \
    "$qmk_tree/builddefs" "$qmk_tree/data" "$qmk_tree/drivers" "$qmk_tree/layouts/default" \
    "$qmk_tree/lib/python" "$qmk_tree/lib/lib8tion" "$qmk_tree/platforms" "$qmk_tree/quantum" \
    "$qmk_tree/tmk_core" "$qmk_tree/util/list_keyboards.sh" \
    "$qmk_tree/keyboards/lily58/config.h" "$qmk_tree/keyboards/lily58/lily58.c" \
    "$qmk_tree/keyboards/lily58/lily58.h" "$qmk_tree/keyboards/lily58/rules.mk" \
    "$qmk_tree/keyboards/lily58/rev1" "$qmk_tree/keyboards/lily58/lib/glcdfont_lily.c" \
    "$qmk_tree/keyboards/lily58/lib/logo_reader.c"

tar -xf "$staging/lufa.tar.gz" -C "$source_dir/lib/lufa" --strip-components=1 "$lufa_tree/LUFA"
patch --batch --fuzz=0 -p1 -d "$source_dir" < patches/avr-gcc.patch
touch "$source_dir/.ready"
mv -T -- "$source_dir" "$destination" || test -f "$destination/.ready"
