// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "anttoken.h"
#include "antthemeengine.h"

#include <QtCore/qhash.h>
#include <QtQml/qjsengine.h>

AntToken::AntToken(const AntSeed &seed) : m_seed(seed)
{
    const AntThemeEngine::TokenSet tokens = AntThemeEngine::derive(seed);
#include "anttoken_assign.inc"
}

AntToken *AntToken::get(const AntSeed &seed)
{
    // One immutable token object per seed, shared by every item using it and
    // kept until the application exits (QML holds plain pointers to it).
    static QHash<AntSeed, AntToken *> cache;
    AntToken *&token = cache[seed];
    if (!token) {
        token = new AntToken(seed);
        QJSEngine::setObjectOwnership(token, QJSEngine::CppOwnership);
    }
    return token;
}
