// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#pragma once

#include <QtCore/qobject.h>
#include <QtQml/qqml.h>

// `GalleryApp` singleton. A Qt Quick Controls style is fixed for the life of
// a process, so switching design system restarts the gallery.
class GalleryApp : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString design READ design CONSTANT FINAL)
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit GalleryApp(QObject *parent = nullptr);

    static void setDesign(const QString &design);
    QString design() const;

    // Relaunches the gallery with another design system on `page`.
    Q_INVOKABLE void switchDesign(const QString &design, const QString &theme) const;
};
