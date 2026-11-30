// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Facet gallery. Run it normally to browse every control, or use --grab to
// render a page headless (no window is shown; GPU via OpenGL) into a PNG. That is how
// the README screenshots are produced:
//
//   facet-gallery --design ant --page Buttons --theme dark --grab buttons-dark.png
//
#include <QtCore/qcommandlineparser.h>
#include <QtCore/qelapsedtimer.h>
#include <QtGui/qguiapplication.h>
#include <QtGui/qimage.h>
#include <QtGui/rhi/qrhi.h>
#include <QtQml/qqmlapplicationengine.h>
#include <QtQml/qqmlcomponent.h>
#include <QtQuick/qquickitem.h>
#include <QtQuick/qquickrendercontrol.h>
#include <QtQuick/qquickrendertarget.h>
#include <QtQuick/qquickwindow.h>
#include <QtQuickControls2/qquickstyle.h>

#include "galleryapp.h"

#include <memory>

namespace {

// Renders the gallery item (`component`) into an offscreen texture and saves it.
int grab(QQmlEngine &engine, const char *componentName, const QVariantMap &props, QSize size,
         qreal dpr, const QString &file)
{
    // The window is never shown; QQuickRenderControl renders into a texture
    // with the GPU, so shadows and other shader effects look as on screen.
    QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL);

    QQuickRenderControl control;
    QQuickWindow window(&control);
    window.setColor(Qt::transparent);
    window.resize(size);
    // The window is never shown, so nothing resizes its content item (and the
    // popup overlay that follows it); do it here or popups get squeezed.
    window.contentItem()->setSize(size);
    if (!control.initialize()) {
        qWarning("could not initialize the scene graph");
        return 2;
    }

    QRhi *rhi = control.rhi();
    const QSize pixels = (QSizeF(size) * dpr).toSize();
    std::unique_ptr<QRhiTexture> texture(rhi->newTexture(
        QRhiTexture::RGBA8, pixels, 1,
        QRhiTexture::RenderTarget | QRhiTexture::UsedAsTransferSource));
    texture->create();
    std::unique_ptr<QRhiRenderBuffer> depth(
        rhi->newRenderBuffer(QRhiRenderBuffer::DepthStencil, pixels, 1));
    depth->create();
    QRhiTextureRenderTargetDescription desc{QRhiColorAttachment(texture.get())};
    desc.setDepthStencilBuffer(depth.get());
    std::unique_ptr<QRhiTextureRenderTarget> target(rhi->newTextureRenderTarget(desc));
    std::unique_ptr<QRhiRenderPassDescriptor> pass(target->newCompatibleRenderPassDescriptor());
    target->setRenderPassDescriptor(pass.get());
    target->create();
    QQuickRenderTarget rt = QQuickRenderTarget::fromRhiRenderTarget(target.get());
    rt.setDevicePixelRatio(dpr);
    window.setRenderTarget(rt);

    QQmlComponent component(&engine, "Facet.Gallery", componentName);
    std::unique_ptr<QObject> object(component.createWithInitialProperties(props));
    auto *item = qobject_cast<QQuickItem *>(object.get());
    if (!item) {
        qWarning() << component.errorString();
        return 1;
    }
    item->setParentItem(window.contentItem());
    item->setSize(size);

    auto renderFrame = [&control] {
        control.polishItems();
        control.beginFrame();
        control.sync();
        control.render();
        control.endFrame();
    };

    // Run the event loop for a while so fonts load and enter animations finish.
    QElapsedTimer timer;
    timer.start();
    while (timer.elapsed() < 700) {
        QCoreApplication::processEvents(QEventLoop::AllEvents, 16);
        renderFrame();
    }

    QRhiReadbackResult result;
    control.polishItems();
    control.beginFrame();
    control.sync();
    control.render();
    QRhiResourceUpdateBatch *batch = rhi->nextResourceUpdateBatch();
    batch->readBackTexture(texture.get(), &result);
    control.commandBuffer()->resourceUpdate(batch);
    control.endFrame();

    QImage image(reinterpret_cast<const uchar *>(result.data.constData()),
                 result.pixelSize.width(), result.pixelSize.height(),
                 QImage::Format_RGBA8888_Premultiplied);
    if (rhi->isYUpInFramebuffer())
        image = image.flipped();
    image.setDevicePixelRatio(dpr);
    if (!image.copy().save(file)) {
        qWarning("could not save %s", qPrintable(file));
        return 2;
    }
    return 0;
}

} // namespace

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Facet Gallery"));

    QCommandLineParser parser;
    parser.addHelpOption();
    const QCommandLineOption designOpt(QStringLiteral("design"), QStringLiteral("Design system: blueprint or ant."), QStringLiteral("name"), QStringLiteral("blueprint"));
    const QCommandLineOption pageOpt(QStringLiteral("page"), QStringLiteral("Page to open."), QStringLiteral("name"));
    const QCommandLineOption themeOpt(QStringLiteral("theme"), QStringLiteral("light, dark or system."), QStringLiteral("theme"), QStringLiteral("system"));
    const QCommandLineOption grabOpt(QStringLiteral("grab"), QStringLiteral("Render headless into <file> (PNG) and quit."), QStringLiteral("file"));
    const QCommandLineOption sizeOpt(QStringLiteral("size"), QStringLiteral("Size, e.g. 1200x800."), QStringLiteral("WxH"), QStringLiteral("1200x800"));
    const QCommandLineOption dprOpt(QStringLiteral("dpr"), QStringLiteral("Device pixel ratio for --grab."), QStringLiteral("ratio"), QStringLiteral("1"));
    const QCommandLineOption bareOpt(QStringLiteral("bare"), QStringLiteral("Hide the sidebar, show only the page."));
    parser.addOptions({designOpt, pageOpt, themeOpt, grabOpt, sizeOpt, dprOpt, bareOpt});
    parser.process(app);

    // The one line an application needs: every QtQuick.Controls type in the
    // app is now drawn by the chosen Facet design system.
    const bool ant = parser.value(designOpt).compare(QLatin1String("ant"), Qt::CaseInsensitive) == 0;
    QQuickStyle::setStyle(ant ? QStringLiteral("Facet.Ant") : QStringLiteral("Facet.Blueprint"));
    GalleryApp::setDesign(ant ? QStringLiteral("ant") : QStringLiteral("blueprint"));
    const char *galleryComponent = ant ? "AntGallery" : "BlueprintGallery";

    QSize size(1200, 800);
    if (const QStringList wh = parser.value(sizeOpt).split(QLatin1Char('x')); wh.size() == 2)
        size = QSize(wh[0].toInt(), wh[1].toInt());

    QVariantMap props;
    // Pages default to the first one of each gallery.
    props.insert(QStringLiteral("page"), parser.value(pageOpt));
    props.insert(QStringLiteral("themeName"), parser.value(themeOpt));
    props.insert(QStringLiteral("bare"), parser.isSet(bareOpt));

    QQmlApplicationEngine engine;
    if (parser.isSet(grabOpt))
        return grab(engine, galleryComponent, props, size, parser.value(dprOpt).toDouble(), parser.value(grabOpt));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    props.insert(QStringLiteral("width"), size.width());
    props.insert(QStringLiteral("height"), size.height());
    props.insert(QStringLiteral("galleryComponent"), QString::fromLatin1(galleryComponent));
    engine.setInitialProperties(props);
    engine.loadFromModule("Facet.Gallery", "Main");
    return app.exec();
}
