// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Port of Ant Design's token derivation. Each section names the antd /
// @ant-design source file it follows; keep the arithmetic in the same order
// as the JavaScript (this file is compiled with -ffp-contract=off so the
// compiler does not fuse multiply-adds either), or values drift by a step
// at rounding boundaries.
#include "antthemeengine.h"
#include "anttoken.h"

#include <QtCore/qloggingcategory.h>
#include <QtCore/qregularexpression.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <optional>

Q_LOGGING_CATEGORY(lcAntTheme, "facet.ant.theme")

namespace AntThemeEngine {
namespace {

// JavaScript's Math.round: halves round towards +infinity.
double jsRound(double x)
{
    if (!std::isfinite(x))
        return x;
    const double f = std::floor(x);
    return x - f >= 0.5 ? f + 1 : f;
}

// JavaScript's Math.E.
constexpr double kMathE = 2.718281828459045;

// JavaScript's `%` on doubles.
double jsMod(double a, double b)
{
    return std::fmod(a, b);
}

// ===================================================== @ant-design/fast-color

// fast-color's limitRange(): clamp to [0, max] (max defaults to 255).
double limitRange(double value, double max = 255)
{
    if (value > max)
        return max;
    if (value < 0)
        return 0;
    return value;
}

class FastColor
{
public:
    double r = 0;
    double g = 0;
    double b = 0;
    double a = 1;

    FastColor() = default;

    // new FastColor({ r, g, b, a })
    static FastColor fromRgba(const Rgba &c)
    {
        FastColor f;
        f.r = limitRange(c.r);
        f.g = limitRange(c.g);
        f.b = limitRange(c.b);
        f.a = limitRange(c.a, 1);
        return f;
    }

    // new FastColor('<hex or rgb()/rgba() string>')
    static FastColor fromString(QStringView input)
    {
        FastColor f;
        const QString s = input.trimmed().toString();
        static const QRegularExpression hex(QStringLiteral("^#?[A-F\\d]{3,8}$"),
                                            QRegularExpression::CaseInsensitiveOption);
        if (hex.match(s).hasMatch())
            f.fromHexString(s);
        else if (s.startsWith(QLatin1String("rgb")))
            f.fromRgbString(s);
        else
            qCWarning(lcAntTheme) << "unsupported color" << s;
        return f;
    }

    // A QColor seed, read the way fast-color parses its #rrggbb(aa) string.
    static FastColor fromQColor(const QColor &c)
    {
        const QColor rgb = c.toRgb();
        FastColor f;
        f.r = rgb.red();
        f.g = rgb.green();
        f.b = rgb.blue();
        f.a = rgb.alpha() == 255 ? 1.0 : rgb.alpha() / 255.0;
        return f;
    }

    // new FastColor({ h, s, v, a })
    static FastColor fromHsv(double hIn, double s, double v, double alpha = 1)
    {
        FastColor f;
        const double h = jsMod(jsMod(hIn, 360) + 360, 360);
        f.m_h = h;
        f.m_hsvS = s;
        f.m_v = v;
        f.a = alpha;
        const double vv = jsRound(v * 255);
        f.r = vv;
        f.g = vv;
        f.b = vv;
        if (s <= 0)
            return f;
        const double hh = h / 60;
        const double i = std::floor(hh);
        const double ff = hh - i;
        const double p = jsRound(v * (1.0 - s) * 255);
        const double q = jsRound(v * (1.0 - s * ff) * 255);
        const double t = jsRound(v * (1.0 - s * (1.0 - ff)) * 255);
        switch (int(i)) {
        case 0:
            f.g = t;
            f.b = p;
            break;
        case 1:
            f.r = q;
            f.b = p;
            break;
        case 2:
            f.r = p;
            f.b = t;
            break;
        case 3:
            f.r = p;
            f.g = q;
            break;
        case 4:
            f.r = t;
            f.g = p;
            break;
        case 5:
        default:
            f.g = p;
            f.b = q;
            break;
        }
        return f;
    }

    // new FastColor({ h, s, l, a })
    static FastColor fromHsl(double hIn, double s, double l, double alpha = 1)
    {
        FastColor f;
        const double h = jsMod(jsMod(hIn, 360) + 360, 360);
        f.m_h = h;
        f.m_hslS = s;
        f.m_l = l;
        f.a = alpha;
        if (s <= 0) {
            const double rgb = jsRound(l * 255);
            f.r = rgb;
            f.g = rgb;
            f.b = rgb;
            return f;
        }
        double r = 0, g = 0, b = 0;
        const double huePrime = h / 60;
        const double chroma = (1 - std::abs(2 * l - 1)) * s;
        const double secondComponent = chroma * (1 - std::abs(jsMod(huePrime, 2) - 1));
        if (huePrime >= 0 && huePrime < 1) {
            r = chroma;
            g = secondComponent;
        } else if (huePrime >= 1 && huePrime < 2) {
            r = secondComponent;
            g = chroma;
        } else if (huePrime >= 2 && huePrime < 3) {
            g = chroma;
            b = secondComponent;
        } else if (huePrime >= 3 && huePrime < 4) {
            g = secondComponent;
            b = chroma;
        } else if (huePrime >= 4 && huePrime < 5) {
            r = secondComponent;
            b = chroma;
        } else if (huePrime >= 5 && huePrime < 6) {
            r = chroma;
            b = secondComponent;
        }
        const double lightnessModification = l - chroma / 2;
        f.r = jsRound((r + lightnessModification) * 255);
        f.g = jsRound((g + lightnessModification) * 255);
        f.b = jsRound((b + lightnessModification) * 255);
        return f;
    }

    double getMax()
    {
        if (!m_max)
            m_max = std::max({ r, g, b });
        return *m_max;
    }
    double getMin()
    {
        if (!m_min)
            m_min = std::min({ r, g, b });
        return *m_min;
    }
    double getHue()
    {
        if (!m_h) {
            const double delta = getMax() - getMin();
            if (delta == 0) {
                m_h = 0.0;
            } else {
                m_h = jsRound(60 * (r == getMax() ? (g - b) / delta + (g < b ? 6 : 0)
                                    : g == getMax() ? (b - r) / delta + 2
                                                    : (r - g) / delta + 4));
            }
        }
        return *m_h;
    }
    double getHsvSaturation()
    {
        if (!m_hsvS) {
            const double delta = getMax() - getMin();
            m_hsvS = delta == 0 ? 0.0 : delta / getMax();
        }
        return *m_hsvS;
    }
    double getLightness()
    {
        if (!m_l)
            m_l = (getMax() + getMin()) / 510;
        return *m_l;
    }
    double getValue()
    {
        if (!m_v)
            m_v = getMax() / 255;
        return *m_v;
    }

    // fast-color's darken/lighten use getSaturation(), i.e. the HSV
    // saturation, as the HSL saturation. Kept as is.
    FastColor darken(double amount = 10)
    {
        const double h = getHue();
        const double s = getHsvSaturation();
        double l = getLightness() - amount / 100;
        if (l < 0)
            l = 0;
        return fromHsl(h, s, l, a);
    }
    FastColor lighten(double amount = 10)
    {
        const double h = getHue();
        const double s = getHsvSaturation();
        double l = getLightness() + amount / 100;
        if (l > 1)
            l = 1;
        return fromHsl(h, s, l, a);
    }

    // Mix `input` into this color, amount 0..100.
    FastColor mix(const FastColor &input, double amount = 50) const
    {
        const double p = amount / 100;
        auto calc = [&](double mine, double theirs) { return (theirs - mine) * p + mine; };
        return fromRgba({ jsRound(calc(r, input.r)), jsRound(calc(g, input.g)),
                          jsRound(calc(b, input.b)), jsRound(calc(a, input.a) * 100) / 100 });
    }

    // clone().setA(value)
    FastColor setA(double value) const
    {
        FastColor c = *this;
        c.a = limitRange(value, 1);
        return c;
    }

    Rgba rgba() const { return { r, g, b, a }; }

    // The color after toHexString() and parsing that string again: hex
    // keeps an 8-bit alpha (and only writes it when alpha < 1).
    Rgba viaHexString() const
    {
        Rgba c = rgba();
        if (c.a >= 0 && c.a < 1)
            c.a = jsRound(c.a * 255) / 255;
        return c;
    }

private:
    void fromHexString(const QString &s)
    {
        const QString w = s.startsWith(QLatin1Char('#')) ? s.mid(1) : s;
        auto connect = [&](qsizetype i1, qsizetype i2) {
            return double(QStringView(w).mid(i1, 1).toString().append(w.at(i2)).toInt(nullptr, 16));
        };
        if (w.size() < 6) {
            r = connect(0, 0);
            g = connect(1, 1);
            b = connect(2, 2);
            a = w.size() > 3 ? connect(3, 3) / 255 : 1;
        } else {
            r = connect(0, 1);
            g = connect(2, 3);
            b = connect(4, 5);
            a = w.size() > 7 ? connect(6, 7) / 255 : 1;
        }
    }

    // splitColorStr() for rgb()/rgba().
    void fromRgbString(const QString &s)
    {
        QString inner = s;
        const qsizetype open = inner.indexOf(QLatin1Char('('));
        if (open >= 0)
            inner = inner.mid(open + 1);
        const qsizetype close = inner.indexOf(QLatin1Char(')'));
        if (close >= 0)
            inner = inner.left(close);
        static const QRegularExpression number(QStringLiteral("\\d*\\.?\\d+%?"));
        QStringList match;
        for (auto it = number.globalMatch(inner); it.hasNext();)
            match.append(it.next().captured(0));
        double cells[4] = { 0, 0, 0, 1 };
        for (int i = 0; i < 3; ++i) {
            const QString txt = i < match.size() ? match.at(i) : QString();
            const double num = txt.isEmpty() ? 0 : QStringView(txt).toString().remove(QLatin1Char('%')).toDouble();
            cells[i] = txt.contains(QLatin1Char('%')) ? jsRound(num / 100 * 255) : num;
        }
        if (match.size() > 3) {
            const QString txt = match.at(3);
            const double num = QString(txt).remove(QLatin1Char('%')).toDouble();
            cells[3] = txt.contains(QLatin1Char('%')) ? num / 100 : num;
        }
        r = cells[0];
        g = cells[1];
        b = cells[2];
        a = cells[3];
    }

    std::optional<double> m_h;
    std::optional<double> m_hslS;
    std::optional<double> m_hsvS;
    std::optional<double> m_l;
    std::optional<double> m_v;
    std::optional<double> m_max;
    std::optional<double> m_min;
};

FastColor parse(const char *css)
{
    return FastColor::fromString(QString::fromLatin1(css));
}

// ===================================================== @ant-design/colors

constexpr double hueStep = 2;
constexpr double saturationStep = 0.16;
constexpr double saturationStep2 = 0.05;
constexpr double brightnessStep1 = 0.05;
constexpr double brightnessStep2 = 0.15;
constexpr int lightColorCount = 5;
constexpr int darkColorCount = 4;

struct DarkColorMapEntry
{
    int index;
    double amount;
};
constexpr DarkColorMapEntry darkColorMap[] = {
    { 7, 15 }, { 6, 25 }, { 5, 30 }, { 5, 45 }, { 5, 65 },
    { 5, 85 }, { 4, 90 }, { 3, 95 }, { 2, 97 }, { 1, 98 },
};

struct Hsv
{
    double h;
    double s;
    double v;
};

double paletteHue(const Hsv &hsv, int i, bool light)
{
    double hue;
    const double h = jsRound(hsv.h);
    if (h >= 60 && h <= 240)
        hue = light ? h - hueStep * i : h + hueStep * i;
    else
        hue = light ? h + hueStep * i : h - hueStep * i;
    if (hue < 0)
        hue += 360;
    else if (hue >= 360)
        hue -= 360;
    return hue;
}

double paletteSaturation(const Hsv &hsv, int i, bool light)
{
    // grey color don't change saturation
    if (hsv.h == 0 && hsv.s == 0)
        return hsv.s;
    double saturation;
    if (light)
        saturation = hsv.s - saturationStep * i;
    else if (i == darkColorCount)
        saturation = hsv.s + saturationStep;
    else
        saturation = hsv.s + saturationStep2 * i;
    if (saturation > 1)
        saturation = 1;
    if (light && i == lightColorCount && saturation > 0.1)
        saturation = 0.1;
    if (saturation < 0.06)
        saturation = 0.06;
    return jsRound(saturation * 100) / 100;
}

double paletteValue(const Hsv &hsv, int i, bool light)
{
    double value;
    if (light)
        value = hsv.v + brightnessStep1 * i;
    else
        value = hsv.v - brightnessStep2 * i;
    value = std::max(0.0, std::min(1.0, value));
    return jsRound(value * 100) / 100;
}

// generate(color, { theme, backgroundColor }) -> 10 colors (as their hex
// strings would parse back).
QList<Rgba> generatePalette(const FastColor &input, bool dark, const FastColor &background)
{
    QList<FastColor> patterns;
    FastColor pColor = input;
    const Hsv hsv{ pColor.getHue(), pColor.getHsvSaturation(), pColor.getValue() };
    for (int i = lightColorCount; i > 0; --i)
        patterns.append(FastColor::fromHsv(paletteHue(hsv, i, true), paletteSaturation(hsv, i, true),
                                           paletteValue(hsv, i, true)));
    patterns.append(pColor);
    for (int i = 1; i <= darkColorCount; ++i)
        patterns.append(FastColor::fromHsv(paletteHue(hsv, i, false), paletteSaturation(hsv, i, false),
                                           paletteValue(hsv, i, false)));

    QList<Rgba> result;
    result.reserve(10);
    if (dark) {
        for (const DarkColorMapEntry &entry : darkColorMap)
            result.append(background.mix(patterns.at(entry.index), entry.amount).viaHexString());
    } else {
        for (const FastColor &c : std::as_const(patterns))
            result.append(c.viaHexString());
    }
    return result;
}

const FastColor &defaultDarkBackground()
{
    static const FastColor bg = parse("#141414");
    return bg;
}

QList<Rgba> generateColors(const Rgba &color, bool dark)
{
    return generatePalette(FastColor::fromRgba(color), dark, defaultDarkBackground());
}

// ===================================================== token bags

using Bag = QHash<QString, Value>;

Value number(double n)
{
    Value v;
    v.kind = Value::Number;
    v.number = n;
    return v;
}
Value boolean(bool b)
{
    Value v;
    v.kind = Value::Bool;
    v.boolean = b;
    return v;
}
Value string(const QString &s)
{
    Value v;
    v.kind = Value::String;
    v.string = s;
    return v;
}
Value color(const Rgba &c)
{
    Value v;
    v.kind = Value::Color;
    v.color = c;
    return v;
}
Value duration(double seconds)
{
    Value v;
    v.kind = Value::Duration;
    v.number = seconds;
    return v;
}
Value bezier(double x1, double y1, double x2, double y2)
{
    Value v;
    v.kind = Value::Bezier;
    v.bezier = { x1, y1, x2, y2, 1, 1 };
    return v;
}
Value shadow(const QList<ShadowLayer> &layers)
{
    Value v;
    v.kind = Value::Shadow;
    v.shadow = layers;
    return v;
}

// { ...dst, ...src }
void spread(Bag &dst, const Bag &src)
{
    for (auto it = src.cbegin(); it != src.cend(); ++it)
        dst.insert(it.key(), it.value());
}

double num(const Bag &bag, const QString &key)
{
    return bag.value(key).number;
}

// A color token, read the way antd re-parses its string (no cached HSV/HSL).
FastColor colorOf(const Bag &bag, const QString &key)
{
    return FastColor::fromRgba(bag.value(key).color);
}

// A JS-truthy color token: '' (the unset seeds colorLink, colorBgBase,
// colorTextBase) is falsy.
bool isSetColor(const Bag &bag, const QString &key)
{
    const auto it = bag.constFind(key);
    return it != bag.cend() && it->kind == Value::Color;
}

QString key(const char *name)
{
    return QString::fromLatin1(name);
}

// theme/themes/seed.js: defaultPresetColors (in this order) ...
constexpr const char *defaultPresetKeys[] = {
    "blue", "purple", "cyan", "green", "magenta", "pink", "red",
    "orange", "yellow", "volcano", "geekblue", "gold", "lime",
};
constexpr const char *defaultPresetValues[] = {
    "#1677FF", "#722ED1", "#13C2C2", "#52C41A", "#EB2F96", "#EB2F96", "#F5222D",
    "#FA8C16", "#FADB14", "#FA541C", "#2F54EB", "#FAAD14", "#A0D911",
};
// ... and interface/presetColors.js: PresetColors (gold and lime swapped).
constexpr const char *presetColorKeys[] = {
    "blue", "purple", "cyan", "green", "magenta", "pink", "red",
    "orange", "yellow", "volcano", "geekblue", "lime", "gold",
};

// theme/themes/seed.js
Bag seedTokens(const AntSeed &seed)
{
    Bag t;
    for (size_t i = 0; i < std::size(defaultPresetKeys); ++i)
        t.insert(key(defaultPresetKeys[i]), color(parse(defaultPresetValues[i]).rgba()));
    t.insert(key("colorPrimary"), color(FastColor::fromQColor(seed.colorPrimary).rgba()));
    t.insert(key("colorSuccess"), color(FastColor::fromQColor(seed.colorSuccess).rgba()));
    t.insert(key("colorWarning"), color(FastColor::fromQColor(seed.colorWarning).rgba()));
    t.insert(key("colorError"), color(FastColor::fromQColor(seed.colorError).rgba()));
    t.insert(key("colorInfo"), color(FastColor::fromQColor(seed.colorInfo).rgba()));
    t.insert(key("colorLink"), string(QString()));
    t.insert(key("colorTextBase"), string(QString()));
    t.insert(key("colorBgBase"), string(QString()));
    t.insert(key("fontFamily"), string(QStringLiteral(
        "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial,\n"
        "'Noto Sans', sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol',\n"
        "'Noto Color Emoji'")));
    t.insert(key("fontFamilyCode"), string(QStringLiteral(
        "'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, Courier, monospace")));
    t.insert(key("fontSize"), number(seed.fontSize));
    t.insert(key("lineWidth"), number(1));
    t.insert(key("lineType"), string(QStringLiteral("solid")));
    t.insert(key("motionUnit"), number(0.1));
    t.insert(key("motionBase"), number(0));
    t.insert(key("motionEaseOutCirc"), bezier(0.08, 0.82, 0.17, 1));
    t.insert(key("motionEaseInOutCirc"), bezier(0.78, 0.14, 0.15, 0.86));
    t.insert(key("motionEaseOut"), bezier(0.215, 0.61, 0.355, 1));
    t.insert(key("motionEaseInOut"), bezier(0.645, 0.045, 0.355, 1));
    t.insert(key("motionEaseOutBack"), bezier(0.12, 0.4, 0.29, 1.46));
    t.insert(key("motionEaseInBack"), bezier(0.71, -0.46, 0.88, 0.6));
    t.insert(key("motionEaseInQuint"), bezier(0.755, 0.05, 0.855, 0.06));
    t.insert(key("motionEaseOutQuint"), bezier(0.23, 1, 0.32, 1));
    t.insert(key("borderRadius"), number(seed.borderRadius));
    t.insert(key("sizeUnit"), number(4));
    t.insert(key("sizeStep"), number(4));
    t.insert(key("sizePopupArrow"), number(16));
    t.insert(key("controlHeight"), number(seed.controlHeight));
    t.insert(key("zIndexBase"), number(0));
    t.insert(key("zIndexPopupBase"), number(1000));
    t.insert(key("opacityImage"), number(1));
    t.insert(key("wireframe"), boolean(false));
    t.insert(key("focusOutline"), boolean(true));
    t.insert(key("motion"), boolean(true));
    return t;
}

// ----------------------------------------------- default/colors.js, dark/colors.js

// generateColorPalettes(): palette index 1..10 -> color (index 0 unused).
using Palette = std::array<Rgba, 11>;

Palette lightColorPalettes(const Rgba &base)
{
    const QList<Rgba> c = generateColors(base, false);
    return { Rgba{}, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[4], c[5], c[6] };
}

Palette darkColorPalettes(const Rgba &base)
{
    const QList<Rgba> c = generateColors(base, true);
    return { Rgba{}, c[0], c[1], c[2], c[3], c[6], c[5], c[4], c[6], c[5], c[4] };
}

// colorAlgorithm.js getAlphaColor(base, alpha): FastColor(base).setA(alpha)
Rgba alphaColor(const FastColor &base, double alpha)
{
    return base.setA(alpha).rgba();
}

Bag lightNeutralPalettes()
{
    FastColor bgBase = parse("#fff");
    const FastColor textBase = parse("#000");
    // getSolidColor(base, brightness): FastColor(base).darken(brightness).toHexString()
    auto solid = [](const FastColor &base, double brightness) {
        FastColor c = base;
        return c.darken(brightness).viaHexString();
    };
    Bag t;
    t.insert(key("colorBgBase"), color(bgBase.rgba()));
    t.insert(key("colorTextBase"), color(textBase.rgba()));
    t.insert(key("colorShadow"), color(parse("#000").rgba()));
    t.insert(key("colorText"), color(alphaColor(textBase, 0.88)));
    t.insert(key("colorTextSecondary"), color(alphaColor(textBase, 0.65)));
    t.insert(key("colorTextTertiary"), color(alphaColor(textBase, 0.45)));
    t.insert(key("colorTextQuaternary"), color(alphaColor(textBase, 0.25)));
    t.insert(key("colorFill"), color(alphaColor(textBase, 0.15)));
    t.insert(key("colorFillSecondary"), color(alphaColor(textBase, 0.06)));
    t.insert(key("colorFillTertiary"), color(alphaColor(textBase, 0.04)));
    t.insert(key("colorFillQuaternary"), color(alphaColor(textBase, 0.02)));
    t.insert(key("colorBgSolid"), color(alphaColor(textBase, 1)));
    t.insert(key("colorBgSolidHover"), color(alphaColor(textBase, 0.75)));
    t.insert(key("colorBgSolidActive"), color(alphaColor(textBase, 0.95)));
    t.insert(key("colorBgLayout"), color(solid(bgBase, 4)));
    t.insert(key("colorBgContainer"), color(solid(bgBase, 0)));
    t.insert(key("colorBgElevated"), color(solid(bgBase, 0)));
    t.insert(key("colorBgSpotlight"), color(alphaColor(textBase, 0.85)));
    t.insert(key("colorBgBlur"), color(Rgba{ 0, 0, 0, 0 }));   // 'transparent'
    t.insert(key("colorBorder"), color(solid(bgBase, 15)));
    t.insert(key("colorBorderDisabled"), color(solid(bgBase, 15)));
    t.insert(key("colorBorderSecondary"), color(solid(bgBase, 6)));
    return t;
}

Bag darkNeutralPalettes()
{
    const FastColor bgBase = parse("#000");
    const FastColor textBase = parse("#fff");
    // getSolidColor(base, brightness): FastColor(base).lighten(brightness).toHexString()
    auto solid = [](const FastColor &base, double brightness) {
        FastColor c = base;
        return c.lighten(brightness).viaHexString();
    };
    Bag t;
    t.insert(key("colorBgBase"), color(bgBase.rgba()));
    t.insert(key("colorTextBase"), color(textBase.rgba()));
    t.insert(key("colorShadow"), color(FastColor::fromString(u"rgba(255, 255, 255, 0.2)").rgba()));
    t.insert(key("colorText"), color(alphaColor(textBase, 0.85)));
    t.insert(key("colorTextSecondary"), color(alphaColor(textBase, 0.65)));
    t.insert(key("colorTextTertiary"), color(alphaColor(textBase, 0.45)));
    t.insert(key("colorTextQuaternary"), color(alphaColor(textBase, 0.25)));
    t.insert(key("colorFill"), color(alphaColor(textBase, 0.18)));
    t.insert(key("colorFillSecondary"), color(alphaColor(textBase, 0.12)));
    t.insert(key("colorFillTertiary"), color(alphaColor(textBase, 0.08)));
    t.insert(key("colorFillQuaternary"), color(alphaColor(textBase, 0.04)));
    t.insert(key("colorBgSolid"), color(alphaColor(textBase, 0.95)));
    t.insert(key("colorBgSolidHover"), color(alphaColor(textBase, 1)));
    t.insert(key("colorBgSolidActive"), color(alphaColor(textBase, 0.9)));
    t.insert(key("colorBgElevated"), color(solid(bgBase, 12)));
    t.insert(key("colorBgContainer"), color(solid(bgBase, 8)));
    t.insert(key("colorBgLayout"), color(solid(bgBase, 0)));
    t.insert(key("colorBgSpotlight"), color(solid(bgBase, 26)));
    t.insert(key("colorBgBlur"), color(alphaColor(textBase, 0.04)));
    t.insert(key("colorBorder"), color(solid(bgBase, 26)));
    t.insert(key("colorBorderDisabled"), color(solid(bgBase, 26)));
    t.insert(key("colorBorderSecondary"), color(solid(bgBase, 19)));
    return t;
}

// ----------------------------------------------- shared/genColorMapToken.js

Bag genColorMapToken(const Bag &seed, bool dark)
{
    auto palettes = [dark](const Rgba &base) {
        return dark ? darkColorPalettes(base) : lightColorPalettes(base);
    };
    const Palette primary = palettes(seed.value(key("colorPrimary")).color);
    const Palette success = palettes(seed.value(key("colorSuccess")).color);
    const Palette warning = palettes(seed.value(key("colorWarning")).color);
    const Palette error = palettes(seed.value(key("colorError")).color);
    const Palette info = palettes(seed.value(key("colorInfo")).color);
    Bag t = dark ? darkNeutralPalettes() : lightNeutralPalettes();

    // colorLink = seed.colorLink || seed.colorInfo
    const Rgba linkBase = isSetColor(seed, key("colorLink")) ? seed.value(key("colorLink")).color
                                                             : seed.value(key("colorInfo")).color;
    const Palette link = palettes(linkBase);
    const Rgba errorBgFilledHover =
        FastColor::fromRgba(error[1]).mix(FastColor::fromRgba(error[3]), 50).viaHexString();

    Bag presetColorTokens;
    for (const char *name : presetColorKeys) {
        const QString k = key(name);
        if (!isSetColor(seed, k))
            continue;
        const Palette p = palettes(seed.value(k).color);
        presetColorTokens.insert(k + QLatin1String("Hover"), color(p[5]));
        presetColorTokens.insert(k + QLatin1String("Active"), color(p[7]));
    }

    auto put = [&t](const char *name, const Rgba &c) { t.insert(key(name), color(c)); };
    put("colorPrimaryBg", primary[1]);
    put("colorPrimaryBgHover", primary[2]);
    put("colorPrimaryBorder", primary[3]);
    put("colorPrimaryBorderHover", primary[4]);
    put("colorPrimaryHover", primary[5]);
    put("colorPrimary", primary[6]);
    put("colorPrimaryActive", primary[7]);
    put("colorPrimaryTextHover", primary[8]);
    put("colorPrimaryText", primary[9]);
    put("colorPrimaryTextActive", primary[10]);

    put("colorSuccessBg", success[1]);
    put("colorSuccessBgHover", success[2]);
    put("colorSuccessBorder", success[3]);
    put("colorSuccessBorderHover", success[4]);
    put("colorSuccessHover", success[4]);
    put("colorSuccess", success[6]);
    put("colorSuccessActive", success[7]);
    put("colorSuccessTextHover", success[8]);
    put("colorSuccessText", success[9]);
    put("colorSuccessTextActive", success[10]);

    put("colorErrorBg", error[1]);
    put("colorErrorBgHover", error[2]);
    put("colorErrorBgFilledHover", errorBgFilledHover);
    put("colorErrorBgActive", error[3]);
    put("colorErrorBorder", error[3]);
    put("colorErrorBorderHover", error[4]);
    put("colorErrorHover", error[5]);
    put("colorError", error[6]);
    put("colorErrorActive", error[7]);
    put("colorErrorTextHover", error[8]);
    put("colorErrorText", error[9]);
    put("colorErrorTextActive", error[10]);

    put("colorWarningBg", warning[1]);
    put("colorWarningBgHover", warning[2]);
    put("colorWarningBorder", warning[3]);
    put("colorWarningBorderHover", warning[4]);
    put("colorWarningHover", warning[4]);
    put("colorWarning", warning[6]);
    put("colorWarningActive", warning[7]);
    put("colorWarningTextHover", warning[8]);
    put("colorWarningText", warning[9]);
    put("colorWarningTextActive", warning[10]);

    put("colorInfoBg", info[1]);
    put("colorInfoBgHover", info[2]);
    put("colorInfoBorder", info[3]);
    put("colorInfoBorderHover", info[4]);
    put("colorInfoHover", info[4]);
    put("colorInfo", info[6]);
    put("colorInfoActive", info[7]);
    put("colorInfoTextHover", info[8]);
    put("colorInfoText", info[9]);
    put("colorInfoTextActive", info[10]);

    put("colorLinkHover", link[4]);
    put("colorLink", link[6]);
    put("colorLinkActive", link[7]);

    spread(t, presetColorTokens);
    put("colorBgMask", parse("#000").setA(0.45).rgba());
    put("colorWhite", parse("#fff").rgba());
    return t;
}

// ----------------------------------------------- shared/genFontSizes.js, genFontMapToken.js

Bag genFontMapToken(double fontSize)
{
    double sizes[10];
    for (int index = 0; index < 10; ++index) {
        const int i = index - 1;
        const double baseSize = fontSize * std::pow(kMathE, i / 5.0);
        const double intSize = index > 1 ? std::floor(baseSize) : std::ceil(baseSize);
        sizes[index] = std::floor(intSize / 2) * 2;
    }
    sizes[1] = fontSize;
    double lineHeights[10];
    for (int i = 0; i < 10; ++i)
        lineHeights[i] = (sizes[i] + 8) / sizes[i];

    const double fontSizeMD = sizes[1];
    const double fontSizeSM = sizes[0];
    const double fontSizeLG = sizes[2];
    const double lineHeight = lineHeights[1];
    const double lineHeightSM = lineHeights[0];
    const double lineHeightLG = lineHeights[2];
    Bag t;
    t.insert(key("fontSizeSM"), number(fontSizeSM));
    t.insert(key("fontSize"), number(fontSizeMD));
    t.insert(key("fontSizeLG"), number(fontSizeLG));
    t.insert(key("fontSizeXL"), number(sizes[3]));
    t.insert(key("fontSizeHeading1"), number(sizes[6]));
    t.insert(key("fontSizeHeading2"), number(sizes[5]));
    t.insert(key("fontSizeHeading3"), number(sizes[4]));
    t.insert(key("fontSizeHeading4"), number(sizes[3]));
    t.insert(key("fontSizeHeading5"), number(sizes[2]));
    t.insert(key("lineHeight"), number(lineHeight));
    t.insert(key("lineHeightLG"), number(lineHeightLG));
    t.insert(key("lineHeightSM"), number(lineHeightSM));
    t.insert(key("fontHeight"), number(jsRound(lineHeight * fontSizeMD)));
    t.insert(key("fontHeightLG"), number(jsRound(lineHeightLG * fontSizeLG)));
    t.insert(key("fontHeightSM"), number(jsRound(lineHeightSM * fontSizeSM)));
    t.insert(key("lineHeightHeading1"), number(lineHeights[6]));
    t.insert(key("lineHeightHeading2"), number(lineHeights[5]));
    t.insert(key("lineHeightHeading3"), number(lineHeights[4]));
    t.insert(key("lineHeightHeading4"), number(lineHeights[3]));
    t.insert(key("lineHeightHeading5"), number(lineHeights[2]));
    return t;
}

// ----------------------------------------------- shared/genSizeMapToken.js

Bag genSizeMapToken(const Bag &token)
{
    const double sizeUnit = num(token, key("sizeUnit"));
    const double sizeStep = num(token, key("sizeStep"));
    Bag t;
    t.insert(key("sizeXXL"), number(sizeUnit * (sizeStep + 8)));
    t.insert(key("sizeXL"), number(sizeUnit * (sizeStep + 4)));
    t.insert(key("sizeLG"), number(sizeUnit * (sizeStep + 2)));
    t.insert(key("sizeMD"), number(sizeUnit * (sizeStep + 1)));
    t.insert(key("sizeMS"), number(sizeUnit * sizeStep));
    t.insert(key("size"), number(sizeUnit * sizeStep));
    t.insert(key("sizeSM"), number(sizeUnit * (sizeStep - 1)));
    t.insert(key("sizeXS"), number(sizeUnit * (sizeStep - 2)));
    t.insert(key("sizeXXS"), number(sizeUnit * (sizeStep - 3)));
    return t;
}

// compact/genCompactSizeMapToken.js
Bag genCompactSizeMapToken(const Bag &token)
{
    const double sizeUnit = num(token, key("sizeUnit"));
    const double sizeStep = num(token, key("sizeStep"));
    const double compactSizeStep = sizeStep - 2;
    Bag t;
    t.insert(key("sizeXXL"), number(sizeUnit * (compactSizeStep + 10)));
    t.insert(key("sizeXL"), number(sizeUnit * (compactSizeStep + 6)));
    t.insert(key("sizeLG"), number(sizeUnit * (compactSizeStep + 2)));
    t.insert(key("sizeMD"), number(sizeUnit * (compactSizeStep + 2)));
    t.insert(key("sizeMS"), number(sizeUnit * (compactSizeStep + 1)));
    t.insert(key("size"), number(sizeUnit * compactSizeStep));
    t.insert(key("sizeSM"), number(sizeUnit * compactSizeStep));
    t.insert(key("sizeXS"), number(sizeUnit * (compactSizeStep - 1)));
    t.insert(key("sizeXXS"), number(sizeUnit * (compactSizeStep - 1)));
    return t;
}

// ----------------------------------------------- shared/genControlHeight.js

Bag genControlHeight(double controlHeight)
{
    Bag t;
    t.insert(key("controlHeightSM"), number(controlHeight * 0.75));
    t.insert(key("controlHeightXS"), number(controlHeight * 0.5));
    t.insert(key("controlHeightLG"), number(controlHeight * 1.25));
    return t;
}

// ----------------------------------------------- shared/genRadius.js, genCommonMapToken.js

Bag genRadius(double radiusBase)
{
    double radiusLG = radiusBase;
    double radiusSM = radiusBase;
    double radiusXS = radiusBase;
    double radiusOuter = radiusBase;

    if (radiusBase < 6 && radiusBase >= 5)
        radiusLG = radiusBase + 1;
    else if (radiusBase < 16 && radiusBase >= 6)
        radiusLG = radiusBase + 2;
    else if (radiusBase >= 16)
        radiusLG = 16;

    if (radiusBase < 7 && radiusBase >= 5)
        radiusSM = 4;
    else if (radiusBase < 8 && radiusBase >= 7)
        radiusSM = 5;
    else if (radiusBase < 14 && radiusBase >= 8)
        radiusSM = 6;
    else if (radiusBase < 16 && radiusBase >= 14)
        radiusSM = 7;
    else if (radiusBase >= 16)
        radiusSM = 8;

    if (radiusBase < 6 && radiusBase >= 2)
        radiusXS = 1;
    else if (radiusBase >= 6)
        radiusXS = 2;

    if (radiusBase > 4 && radiusBase < 8)
        radiusOuter = 4;
    else if (radiusBase >= 8)
        radiusOuter = 6;

    Bag t;
    t.insert(key("borderRadius"), number(radiusBase));
    t.insert(key("borderRadiusXS"), number(radiusXS));
    t.insert(key("borderRadiusSM"), number(radiusSM));
    t.insert(key("borderRadiusLG"), number(radiusLG));
    t.insert(key("borderRadiusOuter"), number(radiusOuter));
    return t;
}

// `${x.toFixed(1)}s`, read back as seconds.
double toFixed1Seconds(double x)
{
    return QString::number(x, 'f', 1).toDouble();
}

Bag genCommonMapToken(const Bag &token)
{
    const double motionUnit = num(token, key("motionUnit"));
    const double motionBase = num(token, key("motionBase"));
    Bag t;
    t.insert(key("motionDurationFast"), duration(toFixed1Seconds(motionBase + motionUnit)));
    t.insert(key("motionDurationMid"), duration(toFixed1Seconds(motionBase + motionUnit * 2)));
    t.insert(key("motionDurationSlow"), duration(toFixed1Seconds(motionBase + motionUnit * 3)));
    t.insert(key("lineWidthBold"), number(num(token, key("lineWidth")) + 1));
    spread(t, genRadius(num(token, key("borderRadius"))));
    return t;
}

// ----------------------------------------------- themes/default/index.js

Bag presetPalettes(const Bag &token, bool dark)
{
    Bag t;
    for (const char *name : defaultPresetKeys) {
        const QString k = key(name);
        // seed preset == presetPrimaryColors, so antd uses presetPalettes,
        // which equal generate() of the preset (checked by the tests).
        const QList<Rgba> colors = generateColors(token.value(k).color, dark);
        for (int i = 0; i < 10; ++i)
            t.insert(k + QString::number(i + 1), color(colors.at(i)));
    }
    return t;
}

Bag defaultDerivative(const Bag &token)
{
    Bag t = token;
    spread(t, presetPalettes(token, false));
    spread(t, genColorMapToken(token, false));
    spread(t, genFontMapToken(num(token, key("fontSize"))));
    spread(t, genSizeMapToken(token));
    spread(t, genControlHeight(num(token, key("controlHeight"))));
    spread(t, genCommonMapToken(token));
    return t;
}

// ----------------------------------------------- themes/dark/index.js

Bag darkDerivative(const Bag &token, const Bag *mapToken)
{
    Bag t = mapToken ? *mapToken : defaultDerivative(token);
    const Bag colorMapToken = genColorMapToken(token, true);

    Bag presetHoverActive;
    for (const char *name : presetColorKeys) {
        const QString k = key(name);
        if (!isSetColor(token, k))
            continue;
        const Palette p = darkColorPalettes(token.value(k).color);
        presetHoverActive.insert(k + QLatin1String("Hover"), color(p[7]));
        presetHoverActive.insert(k + QLatin1String("Active"), color(p[5]));
    }

    spread(t, presetPalettes(token, true));
    spread(t, colorMapToken);
    spread(t, presetHoverActive);
    t.insert(key("colorPrimaryBg"), colorMapToken.value(key("colorPrimaryBorder")));
    t.insert(key("colorPrimaryBgHover"), colorMapToken.value(key("colorPrimaryBorderHover")));
    return t;
}

// ----------------------------------------------- themes/compact/index.js

Bag compactDerivative(const Bag &token, const Bag *mapToken)
{
    Bag t = mapToken ? *mapToken : defaultDerivative(token);
    const double fontSize = num(t, key("fontSizeSM"));
    const double controlHeight = num(t, key("controlHeight")) - 4;
    spread(t, genCompactSizeMapToken(mapToken ? *mapToken : token));
    spread(t, genFontMapToken(fontSize));
    t.insert(key("controlHeight"), number(controlHeight));
    spread(t, genControlHeight(controlHeight));
    return t;
}

// ----------------------------------------------- util/getAlphaColor.js

bool isStableColor(double color)
{
    return color >= 0 && color <= 255;
}

// The most transparent color that looks like `front` over `background`.
Rgba alphaOver(const Rgba &front, const Rgba &background)
{
    if (front.a < 1)
        return front;
    const double fR = front.r, fG = front.g, fB = front.b;
    const double bR = background.r, bG = background.g, bB = background.b;
    for (double fA = 0.01; fA <= 1; fA += 0.01) {
        const double r = jsRound((fR - bR * (1 - fA)) / fA);
        const double g = jsRound((fG - bG * (1 - fA)) / fA);
        const double b = jsRound((fB - bB * (1 - fA)) / fA);
        if (isStableColor(r) && isStableColor(g) && isStableColor(b))
            return FastColor::fromRgba({ r, g, b, jsRound(fA * 100) / 100 }).rgba();
    }
    return FastColor::fromRgba({ fR, fG, fB, 1 }).rgba();
}

// ----------------------------------------------- util/alias.js

Bag formatToken(const Bag &merged)
{
    Bag mergedToken = merged;
    const FastColor shadowBase = colorOf(mergedToken, key("colorShadow"));
    const double shadowBaseAlpha = shadowBase.a;
    auto shadowColor = [&](double alpha) { return shadowBase.setA(shadowBaseAlpha * alpha).rgba(); };
    auto layer = [&](double x, double y, double blur, double spread, double alpha, bool inset = false) {
        return ShadowLayer{ x, y, blur, spread, shadowColor(alpha), inset };
    };

    if (!mergedToken.value(key("motion")).boolean) {
        mergedToken.insert(key("motionDurationFast"), duration(0));
        mergedToken.insert(key("motionDurationMid"), duration(0));
        mergedToken.insert(key("motionDurationSlow"), duration(0));
    }

    const auto c = [&](const char *name) { return mergedToken.value(key(name)); };
    const auto n = [&](const char *name) { return num(mergedToken, key(name)); };

    Bag t = mergedToken;
    auto set = [&t](const char *name, const Value &v) { t.insert(key(name), v); };

    // Background
    set("colorFillContent", c("colorFillSecondary"));
    set("colorFillContentHover", c("colorFill"));
    set("colorFillAlter", c("colorFillQuaternary"));
    set("colorBgContainerDisabled", c("colorFillTertiary"));
    // Split
    set("colorBorderBg", c("colorBgContainer"));
    set("colorSplit", color(alphaOver(c("colorBorderSecondary").color, c("colorBgContainer").color)));
    // Text
    set("colorTextPlaceholder", c("colorTextQuaternary"));
    set("colorTextDisabled", c("colorTextQuaternary"));
    set("colorTextHeading", c("colorText"));
    set("colorTextLabel", c("colorTextSecondary"));
    set("colorTextDescription", c("colorTextTertiary"));
    set("colorTextLightSolid", c("colorWhite"));
    set("colorHighlight", c("colorError"));
    set("colorBgTextHover", c("colorFillSecondary"));
    set("colorBgTextActive", c("colorFill"));
    set("colorIcon", c("colorTextTertiary"));
    set("colorIconHover", c("colorText"));
    set("colorErrorOutline", color(alphaOver(c("colorErrorBg").color, c("colorBgContainer").color)));
    set("colorWarningOutline", color(alphaOver(c("colorWarningBg").color, c("colorBgContainer").color)));
    set("colorErrorAffix", c("colorError"));
    set("colorWarningAffix", c("colorWarning"));
    // Font
    set("fontHeight", number(jsRound(n("fontSize") * n("lineHeight"))));
    set("fontHeightSM", number(jsRound(n("fontSizeSM") * n("lineHeightSM"))));
    set("fontHeightLG", number(jsRound(n("fontSizeLG") * n("lineHeightLG"))));
    set("fontSizeIcon", c("fontSizeSM"));
    // Line
    set("lineWidthFocus", number(c("focusOutline").boolean ? n("lineWidth") * 3 : 0));
    // Control
    set("lineWidth", c("lineWidth"));
    set("controlOutlineWidth", number(n("lineWidth") * 2));
    set("controlInteractiveSize", number(n("controlHeight") / 2));
    set("controlItemBgHover", c("colorFillTertiary"));
    set("controlItemBgActive", c("colorPrimaryBg"));
    set("controlItemBgActiveHover", c("colorPrimaryBgHover"));
    set("controlItemBgActiveDisabled", c("colorFill"));
    set("controlTmpOutline", c("colorFillQuaternary"));
    set("controlOutline", color(alphaOver(c("colorPrimaryBg").color, c("colorBgContainer").color)));
    set("lineType", c("lineType"));
    set("borderRadius", c("borderRadius"));
    set("borderRadiusXS", c("borderRadiusXS"));
    set("borderRadiusSM", c("borderRadiusSM"));
    set("borderRadiusLG", c("borderRadiusLG"));
    set("fontWeightStrong", number(600));
    set("opacityLoading", number(0.65));
    set("linkDecoration", string(QStringLiteral("none")));
    set("linkHoverDecoration", string(QStringLiteral("none")));
    set("linkFocusDecoration", string(QStringLiteral("none")));
    set("controlPaddingHorizontal", number(12));
    set("controlPaddingHorizontalSM", number(8));
    set("paddingXXS", c("sizeXXS"));
    set("paddingXS", c("sizeXS"));
    set("paddingSM", c("sizeSM"));
    set("padding", c("size"));
    set("paddingMD", c("sizeMD"));
    set("paddingLG", c("sizeLG"));
    set("paddingXL", c("sizeXL"));
    set("paddingContentHorizontalLG", c("sizeLG"));
    set("paddingContentVerticalLG", c("sizeMS"));
    set("paddingContentHorizontal", c("sizeMS"));
    set("paddingContentVertical", c("sizeSM"));
    set("paddingContentHorizontalSM", c("size"));
    set("paddingContentVerticalSM", c("sizeXS"));
    set("marginXXS", c("sizeXXS"));
    set("marginXS", c("sizeXS"));
    set("marginSM", c("sizeSM"));
    set("margin", c("size"));
    set("marginMD", c("sizeMD"));
    set("marginLG", c("sizeLG"));
    set("marginXL", c("sizeXL"));
    set("marginXXL", c("sizeXXL"));
    // Shadows
    set("boxShadow", shadow({ layer(0, 6, 16, 0, 0.08), layer(0, 3, 6, -4, 0.12), layer(0, 9, 28, 8, 0.05) }));
    set("boxShadowSecondary", shadow({ layer(0, 6, 16, 0, 0.08), layer(0, 3, 6, -4, 0.12), layer(0, 9, 28, 8, 0.05) }));
    set("boxShadowTertiary", shadow({ layer(0, 1, 2, 0, 0.05), layer(0, 1, 6, -1, 0.03), layer(0, 2, 4, 0, 0.03) }));
    // Screens
    const double screenXS = 480, screenSM = 576, screenMD = 768, screenLG = 992;
    const double screenXL = 1200, screenXXL = 1600, screenXXXL = 1920;
    set("screenXS", number(screenXS));
    set("screenXSMin", number(screenXS));
    set("screenXSMax", number(screenSM - 1));
    set("screenSM", number(screenSM));
    set("screenSMMin", number(screenSM));
    set("screenSMMax", number(screenMD - 1));
    set("screenMD", number(screenMD));
    set("screenMDMin", number(screenMD));
    set("screenMDMax", number(screenLG - 1));
    set("screenLG", number(screenLG));
    set("screenLGMin", number(screenLG));
    set("screenLGMax", number(screenXL - 1));
    set("screenXL", number(screenXL));
    set("screenXLMin", number(screenXL));
    set("screenXLMax", number(screenXXL - 1));
    set("screenXXL", number(screenXXL));
    set("screenXXLMin", number(screenXXL));
    set("screenXXLMax", number(screenXXXL - 1));
    set("screenXXXL", number(screenXXXL));
    set("screenXXXLMin", number(screenXXXL));
    set("boxShadowPopoverArrow", shadow({ layer(2, 2, 5, 0, 0.05) }));
    // drop-shadow() filters have no spread
    set("dropShadowPopover", shadow({ layer(0, 6, 16, 0, 0.08), layer(0, 3, 6, 0, 0.12), layer(0, 9, 28, 0, 0.05) }));
    set("boxShadowCard", shadow({ layer(0, 1, 2, -2, 0.16), layer(0, 3, 6, 0, 0.12), layer(0, 5, 12, 4, 0.09) }));
    set("boxShadowDrawerRight", shadow({ layer(-6, 0, 16, 0, 0.08), layer(-3, 0, 6, -4, 0.12), layer(-9, 0, 28, 8, 0.05) }));
    set("boxShadowDrawerLeft", shadow({ layer(6, 0, 16, 0, 0.08), layer(3, 0, 6, -4, 0.12), layer(9, 0, 28, 8, 0.05) }));
    set("boxShadowDrawerUp", shadow({ layer(0, 6, 16, 0, 0.08), layer(0, 3, 6, -4, 0.12), layer(0, 9, 28, 8, 0.05) }));
    set("boxShadowDrawerDown", shadow({ layer(0, -6, 16, 0, 0.08), layer(0, -3, 6, -4, 0.12), layer(0, -9, 28, 8, 0.05) }));
    set("boxShadowTabsOverflowLeft", shadow({ layer(10, 0, 8, -8, 0.08, true) }));
    set("boxShadowTabsOverflowRight", shadow({ layer(-10, 0, 8, -8, 0.08, true) }));
    set("boxShadowTabsOverflowTop", shadow({ layer(0, 10, 8, -8, 0.08, true) }));
    set("boxShadowTabsOverflowBottom", shadow({ layer(0, -10, 8, -8, 0.08, true) }));
    return t;
}

QColor toQColor(const Rgba &c)
{
    QColor q(int(jsRound(c.r)), int(jsRound(c.g)), int(jsRound(c.b)));
    q.setAlphaF(float(c.a));
    return q;
}

} // namespace

// ===================================================== public API

TokenSet derive(const AntSeed &seed)
{
    const Bag token = seedTokens(seed);
    // cssinjs Theme.getDerivativeToken: algorithms reduce left to right,
    // each getting the previous map token. antd's order: [dark, compact].
    Bag map;
    if (seed.dark && seed.compact) {
        const Bag dark = darkDerivative(token, nullptr);
        map = compactDerivative(token, &dark);
    } else if (seed.dark) {
        map = darkDerivative(token, nullptr);
    } else if (seed.compact) {
        map = compactDerivative(token, nullptr);
    } else {
        map = defaultDerivative(token);
    }
    TokenSet result;
    result.values = formatToken(map);
    return result;
}

QList<QColor> generate(const QColor &color, bool dark, const QColor &background)
{
    const FastColor bg = background.isValid() ? FastColor::fromQColor(background) : defaultDarkBackground();
    const QList<Rgba> palette = generatePalette(FastColor::fromQColor(color), dark, bg);
    QList<QColor> result;
    result.reserve(palette.size());
    for (const Rgba &c : palette)
        result.append(toQColor(c));
    return result;
}

// ===================================================== TokenSet readers

const Value *TokenSet::find(const QString &name, Value::Kind kind) const
{
    const auto it = values.constFind(name);
    if (it == values.cend()) {
        qCWarning(lcAntTheme) << "token" << name << "is not computed by AntThemeEngine";
        return nullptr;
    }
    if (it->kind != kind) {
        qCWarning(lcAntTheme) << "token" << name << "has kind" << it->kind << "expected" << kind;
        return nullptr;
    }
    return &*it;
}

QColor TokenSet::color(const QString &name) const
{
    const Value *v = find(name, Value::Color);
    return v ? toQColor(v->color) : QColor();
}

int TokenSet::integer(const QString &name) const
{
    const Value *v = find(name, Value::Number);
    return v ? int(jsRound(v->number)) : 0;
}

qreal TokenSet::real(const QString &name) const
{
    const Value *v = find(name, Value::Number);
    return v ? v->number : 0.0;
}

int TokenSet::durationMs(const QString &name) const
{
    const Value *v = find(name, Value::Duration);
    return v ? int(jsRound(v->number * 1000)) : 0;
}

QList<qreal> TokenSet::bezier(const QString &name) const
{
    const Value *v = find(name, Value::Bezier);
    return v ? QList<qreal>(v->bezier.cbegin(), v->bezier.cend()) : QList<qreal>();
}

QVariantList TokenSet::shadows(const QString &name) const
{
    QVariantList list;
    const Value *v = find(name, Value::Shadow);
    if (!v)
        return list;
    for (const ShadowLayer &l : v->shadow) {
        list.append(QVariantMap{
            { QStringLiteral("x"), l.x },
            { QStringLiteral("y"), l.y },
            { QStringLiteral("blur"), l.blur },
            { QStringLiteral("spread"), l.spread },
            { QStringLiteral("color"), toQColor(l.color) },
            { QStringLiteral("inset"), l.inset },
        });
    }
    return list;
}

QString TokenSet::string(const QString &name) const
{
    const Value *v = find(name, Value::String);
    return v ? v->string : QString();
}

bool TokenSet::boolean(const QString &name) const
{
    const Value *v = find(name, Value::Bool);
    return v ? v->boolean : false;
}

} // namespace AntThemeEngine
