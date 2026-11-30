// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtCore/qhashfunctions.h>
#include <QtCore/qobject.h>
#include <QtCore/qvariant.h>
#include <QtGui/qcolor.h>
#include <QtQml/qqml.h>

// The seed of an Ant Design theme: what antd's ConfigProvider `theme.token`
// and `theme.algorithm` take. Every other token is derived from it.
struct AntSeed
{
    QColor colorPrimary = QColor(0x16, 0x77, 0xff);
    int borderRadius = 6;
    bool dark = false;      // darkAlgorithm
    bool compact = false;   // compactAlgorithm

    friend bool operator==(const AntSeed &a, const AntSeed &b) noexcept
    {
        return a.colorPrimary == b.colorPrimary && a.borderRadius == b.borderRadius
            && a.dark == b.dark && a.compact == b.compact;
    }
    friend size_t qHash(const AntSeed &s, size_t seed = 0) noexcept
    {
        return qHashMulti(seed, s.colorPrimary.rgba(), s.borderRadius, s.dark, s.compact);
    }
};

// All Ant Design alias tokens for one seed, as computed by antd's
// theme.getDesignToken(). Read it in QML from the attached Ant object:
//
//     Rectangle { color: Ant.token.colorBgContainer; radius: Ant.token.borderRadius }
//
// Instances are shared and immutable; AntToken::get() caches one per seed.
class AntToken : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Read the tokens from the attached property Ant.token")

    // Placeholder subset; the token engine replaces this with every antd
    // alias token (generated).
    Q_PROPERTY(bool dark READ dark CONSTANT FINAL)
    Q_PROPERTY(QColor colorPrimary READ colorPrimary CONSTANT FINAL)

public:
    static AntToken *get(const AntSeed &seed);

    bool dark() const { return m_seed.dark; }
    QColor colorPrimary() const { return m_seed.colorPrimary; }

private:
    explicit AntToken(const AntSeed &seed);
    AntSeed m_seed;
};
