// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include <QtGui/qguiapplication.h>
#include <QtQml/qqmlapplicationengine.h>
#include <QtQuickControls2/qquickstyle.h>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Use Blueprint for every QtQuick.Controls type in the app. Must run
    // before the first QML file that imports QtQuick.Controls is loaded.
    QQuickStyle::setStyle(QStringLiteral("Facet.Blueprint"));

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("Hello", "Main");
    return app.exec();
}
