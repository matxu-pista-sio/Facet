// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design tokens for Qt Quick.
//
// AntToken exposes every alias token antd's theme.getDesignToken() returns,
// computed in C++ by AntThemeEngine (antthemeengine.cpp), a port of antd's
// seed -> map -> alias derivation (default, dark and compact algorithms) and
// of @ant-design/colors' palette generator.
//
// Regenerating when antd updates:
//   1. npm install antd @ant-design/colors @ant-design/fast-color (anywhere)
//   2. node tools/gen_ant_tokens.mjs <that>/node_modules
//      This rewrites anttoken_properties.inc / anttoken_assign.inc (the token
//      list and types) and the fixtures in tests/ant_tokens/fixtures.
//   3. Build and run `ctest -R ant_tokens`. New tokens fail the test until
//      AntThemeEngine::derive() computes them; changed formulas show up as
//      value mismatches.
#pragma once

#include <QtCore/qhashfunctions.h>
#include <QtCore/qlist.h>
#include <QtCore/qobject.h>
#include <QtCore/qstring.h>
#include <QtCore/qvariant.h>
#include <QtGui/qcolor.h>
#include <QtQml/qqml.h>

// The seed of an Ant Design theme: what antd's ConfigProvider `theme.token`
// and `theme.algorithm` take. Every other token is derived from it.
// Colors should be opaque, like antd's seed colors.
struct AntSeed
{
    QColor colorPrimary = QColor(0x16, 0x77, 0xff);
    QColor colorSuccess = QColor(0x52, 0xc4, 0x1a);
    QColor colorWarning = QColor(0xfa, 0xad, 0x14);
    QColor colorError = QColor(0xff, 0x4d, 0x4f);
    QColor colorInfo = QColor(0x16, 0x77, 0xff);
    int borderRadius = 6;
    int fontSize = 14;
    int controlHeight = 32;
    bool dark = false;      // darkAlgorithm
    bool compact = false;   // compactAlgorithm

    friend bool operator==(const AntSeed &a, const AntSeed &b) noexcept
    {
        return a.colorPrimary == b.colorPrimary && a.colorSuccess == b.colorSuccess
            && a.colorWarning == b.colorWarning && a.colorError == b.colorError
            && a.colorInfo == b.colorInfo && a.borderRadius == b.borderRadius
            && a.fontSize == b.fontSize && a.controlHeight == b.controlHeight
            && a.dark == b.dark && a.compact == b.compact;
    }
    friend bool operator!=(const AntSeed &a, const AntSeed &b) noexcept { return !(a == b); }
    friend size_t qHash(const AntSeed &s, size_t seed = 0) noexcept
    {
        return qHashMulti(seed, s.colorPrimary.rgba(), s.colorSuccess.rgba(), s.colorWarning.rgba(),
                          s.colorError.rgba(), s.colorInfo.rgba(), s.borderRadius, s.fontSize,
                          s.controlHeight, s.dark, s.compact);
    }
};

// All Ant Design alias tokens for one seed, as computed by antd's
// theme.getDesignToken(). Read it in QML from the attached Ant object:
//
//     Rectangle { color: Ant.token.colorBgContainer; radius: Ant.token.borderRadius }
//
// Value types: colors are `color`, sizes `int` (or `real` where antd can
// produce fractions, e.g. controlHeightSM), motion durations `int`
// milliseconds, easings a `list<real>` for `easing.bezierCurve`, shadows a
// list of { x, y, blur, spread, color, inset } layers.
//
// Instances are shared and immutable; AntToken::get() caches one per seed.
class AntToken : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Read the tokens from the attached property Ant.token")

    Q_PROPERTY(bool dark READ dark CONSTANT FINAL)
    Q_PROPERTY(bool compact READ compact CONSTANT FINAL)

#include "anttoken_properties.inc"

public:
    // The shared token set for `seed`; created on first use, kept for the
    // lifetime of the application.
    static AntToken *get(const AntSeed &seed);

    const AntSeed &seed() const { return m_seed; }
    bool dark() const { return m_seed.dark; }
    bool compact() const { return m_seed.compact; }

private:
    explicit AntToken(const AntSeed &seed);
    AntSeed m_seed;
};
