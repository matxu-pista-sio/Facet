// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "anttoken.h"

#include <QtCore/qcoreapplication.h>
#include <QtCore/qhash.h>
#include <QtQml/qjsengine.h>

AntToken::AntToken(const AntSeed &seed) : m_seed(seed) { }

AntToken *AntToken::get(const AntSeed &seed)
{
    static QHash<AntSeed, AntToken *> cache;
    AntToken *&token = cache[seed];
    if (!token) {
        token = new AntToken(seed);
        QJSEngine::setObjectOwnership(token, QJSEngine::CppOwnership);
    }
    return token;
}
