// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtQml/qqml.h>
#include <QtQuickControls2/qquickattachedpropertypropagator.h>

// The `Blueprint` attached type: `Blueprint.theme`, `Blueprint.intent`, ...
//
// theme, size and variant propagate down the item/popup/window tree exactly
// like Material.theme does (a Pane with `Blueprint.theme: Blueprint.Dark`
// turns its whole subtree dark, like Blueprint's `.bp6-dark` class).
// intent, rightIcon, loading and alignText only apply to the item they are set on.
class Blueprint : public QQuickAttachedPropertyPropagator
{
    Q_OBJECT
    Q_PROPERTY(Theme theme READ theme WRITE setTheme RESET resetTheme NOTIFY themeChanged FINAL)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged FINAL)
    Q_PROPERTY(Size size READ size WRITE setSize RESET resetSize NOTIFY sizeChanged FINAL)
    Q_PROPERTY(Variant variant READ variant WRITE setVariant RESET resetVariant NOTIFY variantChanged FINAL)
    Q_PROPERTY(Intent intent READ intent WRITE setIntent RESET resetIntent NOTIFY intentChanged FINAL)
    Q_PROPERTY(QString rightIcon READ rightIcon WRITE setRightIcon NOTIFY rightIconChanged FINAL)
    Q_PROPERTY(bool loading READ loading WRITE setLoading NOTIFY loadingChanged FINAL)
    Q_PROPERTY(Qt::Alignment alignText READ alignText WRITE setAlignText NOTIFY alignTextChanged FINAL)
    QML_ELEMENT
    QML_ATTACHED(Blueprint)
    QML_UNCREATABLE("Blueprint is an attached property")

public:
    enum Theme { Light, Dark, System };
    Q_ENUM(Theme)
    enum Intent { NoIntent, Primary, Success, Warning, Danger };
    Q_ENUM(Intent)
    enum Size { Small, Medium, Large };
    Q_ENUM(Size)
    enum Variant { Solid, Minimal, Outlined };
    Q_ENUM(Variant)

    explicit Blueprint(QObject *parent = nullptr);
    static Blueprint *qmlAttachedProperties(QObject *object);

    Theme theme() const { return m_theme; }
    void setTheme(Theme theme);
    void resetTheme();
    bool dark() const;

    Size size() const { return m_size; }
    void setSize(Size size);
    void resetSize();

    Variant variant() const { return m_variant; }
    void setVariant(Variant variant);
    void resetVariant();

    Intent intent() const { return m_intent; }
    void setIntent(Intent intent);
    void resetIntent();

    QString rightIcon() const { return m_rightIcon; }
    void setRightIcon(const QString &icon);

    bool loading() const { return m_loading; }
    void setLoading(bool loading);

    Qt::Alignment alignText() const { return m_alignText; }
    void setAlignText(Qt::Alignment alignment);

Q_SIGNALS:
    void themeChanged();
    void darkChanged();
    void sizeChanged();
    void variantChanged();
    void intentChanged();
    void rightIconChanged();
    void loadingChanged();
    void alignTextChanged();

protected:
    void attachedParentChange(QQuickAttachedPropertyPropagator *newParent,
                              QQuickAttachedPropertyPropagator *oldParent) override;

private:
    void inheritTheme(Theme theme);
    void inheritSize(Size size);
    void inheritVariant(Variant variant);
    Blueprint *parentBlueprint() const;

    Theme m_theme;
    Size m_size = Medium;
    Variant m_variant = Solid;
    Intent m_intent = NoIntent;
    QString m_rightIcon;
    bool m_loading = false;
    Qt::Alignment m_alignText = Qt::AlignHCenter;
    bool m_explicitTheme = false;
    bool m_explicitSize = false;
    bool m_explicitVariant = false;
};
