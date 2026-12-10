// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// QML tests of the Facet.Blueprint core components (tst_*.qml in this
// directory), run with the Facet.Blueprint style.
#include <QtQml/qqmlengine.h>
#include <QtQuickControls2/qquickstyle.h>
#include <QtQuickTest/quicktest.h>

class Setup : public QObject
{
    Q_OBJECT

public slots:
    void applicationAvailable() { QQuickStyle::setStyle(QStringLiteral("Facet.Blueprint")); }
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        engine->addImportPath(QStringLiteral(FACET_QML_IMPORT_PATH));
    }
};

QUICK_TEST_MAIN_WITH_SETUP(blueprint_core, Setup)

#include "tst_blueprint_core.moc"
