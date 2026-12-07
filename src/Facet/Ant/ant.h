// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtGui/qcolor.h>
#include <QtQml/qqml.h>
#include <QtQuickControls2/qquickattachedpropertypropagator.h>

class AntToken;
Q_MOC_INCLUDE("anttoken.h")

// The `Ant` attached type: Ant Design's ConfigProvider and per-component props.
//
// Propagated down the item / popup / window tree, like antd's ConfigProvider:
//   theme, compact                               (antd's dark / compact algorithms)
//   primaryColor, infoColor, successColor, warningColor, errorColor,
//   borderRadius, fontSize, controlHeight        (the theme seed tokens)
//   size                                          (componentSize)
//   wave                                          (the click wave effect)
// Local to the item they are set on:
//   type, variant, danger, ghost, shape, status, loading
//
// `token` is the resolved design token set (antd's theme.useToken()), shared
// by every item with the same seed:
//
//     Rectangle { color: Ant.token.colorPrimaryBg; radius: Ant.token.borderRadiusLG }
class Ant : public QQuickAttachedPropertyPropagator
{
    Q_OBJECT
    Q_PROPERTY(Theme theme READ theme WRITE setTheme RESET resetTheme NOTIFY themeChanged FINAL)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged FINAL)
    Q_PROPERTY(bool compact READ compact WRITE setCompact RESET resetCompact NOTIFY compactChanged FINAL)
    Q_PROPERTY(QColor primaryColor READ primaryColor WRITE setPrimaryColor RESET resetPrimaryColor NOTIFY primaryColorChanged FINAL)
    Q_PROPERTY(int borderRadius READ borderRadius WRITE setBorderRadius RESET resetBorderRadius NOTIFY borderRadiusChanged FINAL)
    Q_PROPERTY(QColor infoColor READ infoColor WRITE setInfoColor RESET resetInfoColor NOTIFY infoColorChanged FINAL)
    Q_PROPERTY(QColor successColor READ successColor WRITE setSuccessColor RESET resetSuccessColor NOTIFY successColorChanged FINAL)
    Q_PROPERTY(QColor warningColor READ warningColor WRITE setWarningColor RESET resetWarningColor NOTIFY warningColorChanged FINAL)
    Q_PROPERTY(QColor errorColor READ errorColor WRITE setErrorColor RESET resetErrorColor NOTIFY errorColorChanged FINAL)
    Q_PROPERTY(int fontSize READ fontSize WRITE setFontSize RESET resetFontSize NOTIFY fontSizeChanged FINAL)
    Q_PROPERTY(int controlHeight READ controlHeight WRITE setControlHeight RESET resetControlHeight NOTIFY controlHeightChanged FINAL)
    Q_PROPERTY(Size size READ size WRITE setSize RESET resetSize NOTIFY sizeChanged FINAL)
    Q_PROPERTY(bool wave READ wave WRITE setWave RESET resetWave NOTIFY waveChanged FINAL)
    Q_PROPERTY(AntToken *token READ token NOTIFY tokenChanged FINAL)

    Q_PROPERTY(Type type READ type WRITE setType NOTIFY typeChanged FINAL)
    Q_PROPERTY(Variant variant READ variant WRITE setVariant NOTIFY variantChanged FINAL)
    Q_PROPERTY(bool danger READ danger WRITE setDanger NOTIFY dangerChanged FINAL)
    Q_PROPERTY(bool ghost READ ghost WRITE setGhost NOTIFY ghostChanged FINAL)
    Q_PROPERTY(Shape shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(Status status READ status WRITE setStatus NOTIFY statusChanged FINAL)
    Q_PROPERTY(bool loading READ loading WRITE setLoading NOTIFY loadingChanged FINAL)
    QML_ELEMENT
    QML_ATTACHED(Ant)
    QML_UNCREATABLE("Ant is an attached property")

public:
    enum Theme { Light, Dark, System };
    Q_ENUM(Theme)
    enum Size { Small, Middle, Large };
    Q_ENUM(Size)
    // Button type (antd `type`).
    enum Type { Default, Primary, Dashed, Text, Link };
    Q_ENUM(Type)
    // Variant of inputs, selects, cards and tags (antd `variant`).
    enum Variant { Outlined, Filled, Borderless, Underlined, Solid };
    Q_ENUM(Variant)
    enum Shape { DefaultShape, Circle, Round };
    Q_ENUM(Shape)
    // Validation status (antd `status` / Form.Item `validateStatus`).
    enum Status { NoStatus, Success, Warning, Error, Validating };
    Q_ENUM(Status)

    explicit Ant(QObject *parent = nullptr);
    static Ant *qmlAttachedProperties(QObject *object);

    Theme theme() const { return m_theme; }
    void setTheme(Theme theme);
    void resetTheme();
    bool dark() const;

    bool compact() const { return m_compact; }
    void setCompact(bool compact);
    void resetCompact();

    QColor primaryColor() const { return m_primaryColor; }
    void setPrimaryColor(const QColor &color);
    void resetPrimaryColor();

    int borderRadius() const { return m_borderRadius; }
    void setBorderRadius(int radius);
    void resetBorderRadius();

    QColor infoColor() const { return m_infoColor; }
    void setInfoColor(const QColor & value);
    void resetInfoColor();

    QColor successColor() const { return m_successColor; }
    void setSuccessColor(const QColor & value);
    void resetSuccessColor();

    QColor warningColor() const { return m_warningColor; }
    void setWarningColor(const QColor & value);
    void resetWarningColor();

    QColor errorColor() const { return m_errorColor; }
    void setErrorColor(const QColor & value);
    void resetErrorColor();

    int fontSize() const { return m_fontSize; }
    void setFontSize(int value);
    void resetFontSize();

    int controlHeight() const { return m_controlHeight; }
    void setControlHeight(int value);
    void resetControlHeight();

    Size size() const { return m_size; }
    void setSize(Size size);
    void resetSize();

    bool wave() const { return m_wave; }
    void setWave(bool wave);
    void resetWave();

    AntToken *token() const;

    Type type() const { return m_type; }
    void setType(Type type);
    Variant variant() const { return m_variant; }
    void setVariant(Variant variant);
    bool danger() const { return m_danger; }
    void setDanger(bool danger);
    bool ghost() const { return m_ghost; }
    void setGhost(bool ghost);
    Shape shape() const { return m_shape; }
    void setShape(Shape shape);
    Status status() const { return m_status; }
    void setStatus(Status status);
    bool loading() const { return m_loading; }
    void setLoading(bool loading);

Q_SIGNALS:
    void themeChanged();
    void darkChanged();
    void compactChanged();
    void primaryColorChanged();
    void borderRadiusChanged();
    void infoColorChanged();
    void successColorChanged();
    void warningColorChanged();
    void errorColorChanged();
    void fontSizeChanged();
    void controlHeightChanged();
    void sizeChanged();
    void waveChanged();
    void tokenChanged();
    void typeChanged();
    void variantChanged();
    void dangerChanged();
    void ghostChanged();
    void shapeChanged();
    void statusChanged();
    void loadingChanged();

protected:
    void attachedParentChange(QQuickAttachedPropertyPropagator *newParent,
                              QQuickAttachedPropertyPropagator *oldParent) override;

private:
    Ant *parentAnt() const;
    void inheritTheme(Theme theme);
    void inheritCompact(bool compact);
    void inheritPrimaryColor(const QColor &color);
    void inheritBorderRadius(int radius);
    void inheritInfoColor(const QColor & value);
    void inheritSuccessColor(const QColor & value);
    void inheritWarningColor(const QColor & value);
    void inheritErrorColor(const QColor & value);
    void inheritFontSize(int value);
    void inheritControlHeight(int value);
    void inheritSize(Size size);
    void inheritWave(bool wave);

    Theme m_theme;
    bool m_compact = false;
    QColor m_primaryColor;
    int m_borderRadius = 6;
    QColor m_infoColor = QColor(0x16, 0x77, 0xff);
    QColor m_successColor = QColor(0x52, 0xc4, 0x1a);
    QColor m_warningColor = QColor(0xfa, 0xad, 0x14);
    QColor m_errorColor = QColor(0xff, 0x4d, 0x4f);
    int m_fontSize = 14;
    int m_controlHeight = 32;
    Size m_size = Middle;
    bool m_wave = true;
    bool m_explicitTheme = false;
    bool m_explicitCompact = false;
    bool m_explicitPrimaryColor = false;
    bool m_explicitBorderRadius = false;
    bool m_explicitInfoColor = false;
    bool m_explicitSuccessColor = false;
    bool m_explicitWarningColor = false;
    bool m_explicitErrorColor = false;
    bool m_explicitFontSize = false;
    bool m_explicitControlHeight = false;
    bool m_explicitSize = false;
    bool m_explicitWave = false;

    Type m_type = Default;
    Variant m_variant = Outlined;
    bool m_danger = false;
    bool m_ghost = false;
    Shape m_shape = DefaultShape;
    Status m_status = NoStatus;
    bool m_loading = false;
};
