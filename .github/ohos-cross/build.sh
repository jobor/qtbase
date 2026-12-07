#!/bin/bash
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR GPL-3.0-only WITH Qt-GPL-exception-1.0

# Cross-builds Qt for HarmonyOS with tools that run on the device.
#
#   build.sh host|target|package
#
# Environment:
#   SRC              qtbase source directory
#   WORK             work directory for builds and output
#   PREFIX           install prefix on the device; the package must be unpacked there
#   OHOS_SDK_ROOT    OpenHarmony SDK, the directory that contains native/
#   VCPKG_INSTALLED  vcpkg install tree of the arm64-ohos-qt triplet
set -euo pipefail

: "${SRC:?}" "${WORK:?}" "${PREFIX:?}"

host() {
    # OHOS_SDK_ROOT makes configure assume a cross build.
    mkdir -p "$WORK/host-build"
    cd "$WORK/host-build"
    # Only the tools are needed, and hosted runners have no OpenGL development files.
    env -u OHOS_SDK_ROOT "$SRC/configure" -prefix "$WORK/host" -release \
        -nomake tests -nomake examples -no-opengl
    cmake --build . --parallel
    cmake --install .
}

target() {
    : "${OHOS_SDK_ROOT:?}" "${VCPKG_INSTALLED:?}"
    mkdir -p "$WORK/target-build"
    cd "$WORK/target-build"
    "$SRC/configure" -prefix "$PREFIX" -release -qt-host-path "$WORK/host" \
        -nomake tests -nomake examples -no-pch -- \
        -DCMAKE_FIND_ROOT_PATH="$VCPKG_INSTALLED" \
        -DQT_FORCE_BUILD_TOOLS=ON
    cmake --build . --parallel
}

package() {
    rm -rf "$WORK/stage"
    DESTDIR="$WORK/stage" cmake --install "$WORK/target-build"
    # Paths in the tarball include the prefix: unpack it with tar -C /.
    tar -C "$WORK/stage" -czf "$WORK/qtbase-ohos-arm64.tar.gz" "${PREFIX#/}"
}

"$1"
