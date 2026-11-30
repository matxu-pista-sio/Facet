// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
#include "galleryapp.h"

#include <QtCore/qcoreapplication.h>
#include <QtCore/qprocess.h>

namespace {
QString &currentDesign()
{
    static QString design = QStringLiteral("blueprint");
    return design;
}
} // namespace

GalleryApp::GalleryApp(QObject *parent) : QObject(parent) { }

void GalleryApp::setDesign(const QString &design) { currentDesign() = design; }
QString GalleryApp::design() const { return currentDesign(); }

void GalleryApp::switchDesign(const QString &design, const QString &theme) const
{
    QProcess::startDetached(QCoreApplication::applicationFilePath(),
                            {QStringLiteral("--design"), design, QStringLiteral("--theme"), theme});
    QCoreApplication::quit();
}
