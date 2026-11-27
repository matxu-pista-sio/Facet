// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "blueprint.h"

#include <QtCore/qmetaobject.h>
#include <QtGui/qguiapplication.h>
#include <QtGui/qstylehints.h>

namespace {

// Global default, overridable with FACET_BLUEPRINT_THEME=Light|Dark|System.
Blueprint::Theme defaultTheme()
{
    static const Blueprint::Theme theme = [] {
        const QByteArray env = qgetenv("FACET_BLUEPRINT_THEME");
        if (env.isEmpty())
            return Blueprint::System;
        bool ok = false;
        const int value = QMetaEnum::fromType<Blueprint::Theme>().keyToValue(env.constData(), &ok);
        return ok ? Blueprint::Theme(value) : Blueprint::System;
    }();
    return theme;
}

// Applies `value` to every attached child that has not set the property itself.
template <typename T, typename Fn>
void propagate(const QList<QQuickAttachedPropertyPropagator *> &children, T value, Fn inherit)
{
    for (QQuickAttachedPropertyPropagator *child : children) {
        if (auto *bp = qobject_cast<Blueprint *>(child))
            (bp->*inherit)(value);
    }
}

} // namespace

Blueprint::Blueprint(QObject *parent)
    : QQuickAttachedPropertyPropagator(parent), m_theme(defaultTheme())
{
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, [this] {
        if (m_theme == System)
            emit darkChanged();
    });
    initialize();
}

Blueprint *Blueprint::qmlAttachedProperties(QObject *object)
{
    return new Blueprint(object);
}

Blueprint *Blueprint::parentBlueprint() const
{
    return qobject_cast<Blueprint *>(attachedParent());
}

bool Blueprint::dark() const
{
    if (m_theme == System)
        return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
    return m_theme == Dark;
}

// --- theme -----------------------------------------------------------------

void Blueprint::setTheme(Theme theme)
{
    m_explicitTheme = true;
    if (m_theme == theme)
        return;
    const bool wasDark = dark();
    m_theme = theme;
    propagate(attachedChildren(), m_theme, &Blueprint::inheritTheme);
    emit themeChanged();
    if (dark() != wasDark)
        emit darkChanged();
}

void Blueprint::inheritTheme(Theme theme)
{
    if (m_explicitTheme || m_theme == theme)
        return;
    const bool wasDark = dark();
    m_theme = theme;
    propagate(attachedChildren(), m_theme, &Blueprint::inheritTheme);
    emit themeChanged();
    if (dark() != wasDark)
        emit darkChanged();
}

void Blueprint::resetTheme()
{
    if (!m_explicitTheme)
        return;
    m_explicitTheme = false;
    const Blueprint *p = parentBlueprint();
    inheritTheme(p ? p->theme() : defaultTheme());
}

// --- size ------------------------------------------------------------------

void Blueprint::setSize(Size size)
{
    m_explicitSize = true;
    if (m_size == size)
        return;
    m_size = size;
    propagate(attachedChildren(), m_size, &Blueprint::inheritSize);
    emit sizeChanged();
}

void Blueprint::inheritSize(Size size)
{
    if (m_explicitSize || m_size == size)
        return;
    m_size = size;
    propagate(attachedChildren(), m_size, &Blueprint::inheritSize);
    emit sizeChanged();
}

void Blueprint::resetSize()
{
    if (!m_explicitSize)
        return;
    m_explicitSize = false;
    const Blueprint *p = parentBlueprint();
    inheritSize(p ? p->size() : Medium);
}

// --- variant ---------------------------------------------------------------

void Blueprint::setVariant(Variant variant)
{
    m_explicitVariant = true;
    if (m_variant == variant)
        return;
    m_variant = variant;
    propagate(attachedChildren(), m_variant, &Blueprint::inheritVariant);
    emit variantChanged();
}

void Blueprint::inheritVariant(Variant variant)
{
    if (m_explicitVariant || m_variant == variant)
        return;
    m_variant = variant;
    propagate(attachedChildren(), m_variant, &Blueprint::inheritVariant);
    emit variantChanged();
}

void Blueprint::resetVariant()
{
    if (!m_explicitVariant)
        return;
    m_explicitVariant = false;
    const Blueprint *p = parentBlueprint();
    inheritVariant(p ? p->variant() : Solid);
}

// --- intent (not propagated) -----------------------------------------------

void Blueprint::setIntent(Intent intent)
{
    if (m_intent == intent)
        return;
    m_intent = intent;
    emit intentChanged();
}

void Blueprint::resetIntent()
{
    setIntent(NoIntent);
}

void Blueprint::setRightIcon(const QString &icon)
{
    if (m_rightIcon == icon)
        return;
    m_rightIcon = icon;
    emit rightIconChanged();
}

void Blueprint::setLoading(bool loading)
{
    if (m_loading == loading)
        return;
    m_loading = loading;
    emit loadingChanged();
}

void Blueprint::setAlignText(Qt::Alignment alignment)
{
    if (m_alignText == alignment)
        return;
    m_alignText = alignment;
    emit alignTextChanged();
}

void Blueprint::attachedParentChange(QQuickAttachedPropertyPropagator *newParent,
                                     QQuickAttachedPropertyPropagator *)
{
    if (auto *p = qobject_cast<Blueprint *>(newParent)) {
        inheritTheme(p->theme());
        inheritSize(p->size());
        inheritVariant(p->variant());
    }
}
