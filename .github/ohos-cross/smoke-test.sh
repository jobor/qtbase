#!/bin/sh
# Copyright (C) 2026 The Qt Company Ltd.
# SPDX-License-Identifier: LicenseRef-Qt-Commercial OR GPL-3.0-only WITH Qt-GPL-exception-1.0

# Runs the installed Qt tools inside dockerharmony.
#
#   smoke-test.sh <prefix>
set -eu

P=$1
T=$(mktemp -d)
cd "$T"

"$P/libexec/moc" --version
"$P/libexec/rcc" --version
"$P/libexec/uic" --version

prefix=$("$P/bin/qtpaths" --query QT_INSTALL_PREFIX)
plugins=$("$P/bin/qtpaths" --query QT_INSTALL_PLUGINS)
echo "prefix: $prefix"
echo "plugins: $plugins"
[ "$prefix" = "$P" ]
[ "$plugins" = "$P/plugins" ]

cat > greeter.h <<'EOF'
#include <QtCore/qobject.h>
class Greeter : public QObject
{
    Q_OBJECT
public:
    Q_INVOKABLE void greet();
};
EOF
"$P/libexec/moc" greeter.h -o moc_greeter.cpp
grep -q "qt_static_metacall" moc_greeter.cpp

echo hello > hello.txt
cat > res.qrc <<'EOF'
<RCC><qresource><file>hello.txt</file></qresource></RCC>
EOF
"$P/libexec/rcc" res.qrc -o qrc_res.cpp
grep -q "qInitResources" qrc_res.cpp

echo "smoke test passed"
