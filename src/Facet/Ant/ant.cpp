// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "ant.h"
#include "anttoken.h"

#include <QtCore/qmetaobject.h>
#include <QtGui/qguiapplication.h>
#include <QtGui/qstylehints.h>

namespace {

// Global defaults, overridable without code:
//   FACET_ANT_THEME=Light|Dark|System, FACET_ANT_PRIMARY_COLOR=#00b96b
Ant::Theme defaultTheme()
{
    static const Ant::Theme theme = [] {
        const QByteArray env = qgetenv("FACET_ANT_THEME");
        bool ok = false;
        const int value = QMetaEnum::fromType<Ant::Theme>().keyToValue(env.constData(), &ok);
        return ok ? Ant::Theme(value) : Ant::System;
    }();
    return theme;
}

QColor defaultPrimaryColor()
{
    static const QColor color = [] {
        const QColor env = QColor::fromString(qEnvironmentVariable("FACET_ANT_PRIMARY_COLOR"));
        return env.isValid() ? env : QColor(0x16, 0x77, 0xff);
    }();
    return color;
}

} // namespace

Ant::Ant(QObject *parent)
    : QQuickAttachedPropertyPropagator(parent),
      m_theme(defaultTheme()),
      m_primaryColor(defaultPrimaryColor())
{
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, [this] {
        if (m_theme == System) {
            emit darkChanged();
            emit tokenChanged();
        }
    });
    initialize();
}

Ant *Ant::qmlAttachedProperties(QObject *object)
{
    return new Ant(object);
}

Ant *Ant::parentAnt() const
{
    return qobject_cast<Ant *>(attachedParent());
}

bool Ant::dark() const
{
    if (m_theme == System)
        return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
    return m_theme == Dark;
}

AntToken *Ant::token() const
{
    AntSeed seed;
    seed.colorPrimary = m_primaryColor;
    seed.borderRadius = m_borderRadius;
    seed.colorInfo = m_infoColor;
    seed.colorSuccess = m_successColor;
    seed.colorWarning = m_warningColor;
    seed.colorError = m_errorColor;
    seed.fontSize = m_fontSize;
    seed.controlHeight = m_controlHeight;
    seed.dark = dark();
    seed.compact = m_compact;
    return AntToken::get(seed);
}

// Propagated properties share one pattern: set() marks the value explicit,
// inherit() takes the parent's value unless explicit, reset() drops the
// explicit value and inherits again. AFTER runs extra signals on a change.
#define FACET_ANT_PROPAGATED(Type, Arg, name, Name, fallback, AFTER)                   \
    void Ant::set##Name(Arg value)                                                     \
    {                                                                                  \
        m_explicit##Name = true;                                                       \
        if (m_##name == value)                                                         \
            return;                                                                    \
        const bool wasDark = dark();                                                   \
        Q_UNUSED(wasDark);                                                             \
        m_##name = value;                                                              \
        for (QQuickAttachedPropertyPropagator *child : attachedChildren()) {           \
            if (auto *ant = qobject_cast<Ant *>(child))                                \
                ant->inherit##Name(m_##name);                                          \
        }                                                                              \
        emit name##Changed();                                                          \
        AFTER                                                                          \
    }                                                                                  \
    void Ant::inherit##Name(Arg value)                                                 \
    {                                                                                  \
        if (m_explicit##Name || m_##name == value)                                     \
            return;                                                                    \
        const bool wasDark = dark();                                                   \
        Q_UNUSED(wasDark);                                                             \
        m_##name = value;                                                              \
        for (QQuickAttachedPropertyPropagator *child : attachedChildren()) {           \
            if (auto *ant = qobject_cast<Ant *>(child))                                \
                ant->inherit##Name(m_##name);                                          \
        }                                                                              \
        emit name##Changed();                                                          \
        AFTER                                                                          \
    }                                                                                  \
    void Ant::reset##Name()                                                            \
    {                                                                                  \
        if (!m_explicit##Name)                                                         \
            return;                                                                    \
        m_explicit##Name = false;                                                      \
        const Ant *p = parentAnt();                                                    \
        inherit##Name(p ? p->name() : fallback);                                       \
    }

#define FACET_ANT_THEME_SIGNALS          \
    if (dark() != wasDark) {             \
        emit darkChanged();              \
        emit tokenChanged();             \
    }
#define FACET_ANT_TOKEN_SIGNALS emit tokenChanged();
#define FACET_ANT_NO_SIGNALS

FACET_ANT_PROPAGATED(Theme, Theme, theme, Theme, defaultTheme(), FACET_ANT_THEME_SIGNALS)
FACET_ANT_PROPAGATED(bool, bool, compact, Compact, false, FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(QColor, const QColor &, primaryColor, PrimaryColor, defaultPrimaryColor(), FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(int, int, borderRadius, BorderRadius, 6, FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(QColor, const QColor &, infoColor, InfoColor, QColor(0x16, 0x77, 0xff), FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(QColor, const QColor &, successColor, SuccessColor, QColor(0x52, 0xc4, 0x1a), FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(QColor, const QColor &, warningColor, WarningColor, QColor(0xfa, 0xad, 0x14), FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(QColor, const QColor &, errorColor, ErrorColor, QColor(0xff, 0x4d, 0x4f), FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(int, int, fontSize, FontSize, 14, FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(int, int, controlHeight, ControlHeight, 32, FACET_ANT_TOKEN_SIGNALS)
FACET_ANT_PROPAGATED(Size, Size, size, Size, Middle, FACET_ANT_NO_SIGNALS)
FACET_ANT_PROPAGATED(bool, bool, wave, Wave, true, FACET_ANT_NO_SIGNALS)

#undef FACET_ANT_PROPAGATED

// Local (non-propagated) properties.
#define FACET_ANT_LOCAL(Type, name, Name)    \
    void Ant::set##Name(Type value)          \
    {                                        \
        if (m_##name == value)               \
            return;                          \
        m_##name = value;                    \
        emit name##Changed();                \
    }

FACET_ANT_LOCAL(Type, type, Type)
FACET_ANT_LOCAL(Variant, variant, Variant)
FACET_ANT_LOCAL(bool, danger, Danger)
FACET_ANT_LOCAL(bool, ghost, Ghost)
FACET_ANT_LOCAL(Shape, shape, Shape)
FACET_ANT_LOCAL(Status, status, Status)
FACET_ANT_LOCAL(bool, loading, Loading)

#undef FACET_ANT_LOCAL

void Ant::attachedParentChange(QQuickAttachedPropertyPropagator *newParent,
                               QQuickAttachedPropertyPropagator *)
{
    if (auto *p = qobject_cast<Ant *>(newParent)) {
        inheritTheme(p->theme());
        inheritCompact(p->compact());
        inheritPrimaryColor(p->primaryColor());
        inheritBorderRadius(p->borderRadius());
        inheritInfoColor(p->infoColor());
        inheritSuccessColor(p->successColor());
        inheritWarningColor(p->warningColor());
        inheritErrorColor(p->errorColor());
        inheritFontSize(p->fontSize());
        inheritControlHeight(p->controlHeight());
        inheritSize(p->size());
        inheritWave(p->wave());
    }
}
