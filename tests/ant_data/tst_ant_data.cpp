// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// QML tests of the Facet.Ant data and navigation extras (tst_*.qml in this
// directory), run with the Facet.Ant style.
#include <QtQml/qqmlengine.h>
#include <QtQuickControls2/qquickstyle.h>
#include <QtQuickTest/quicktest.h>

class Setup : public QObject
{
    Q_OBJECT

public slots:
    void applicationAvailable() { QQuickStyle::setStyle(QStringLiteral("Facet.Ant")); }
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        engine->addImportPath(QStringLiteral(FACET_QML_IMPORT_PATH));
    }
};

QUICK_TEST_MAIN_WITH_SETUP(ant_data, Setup)

#include "tst_ant_data.moc"
