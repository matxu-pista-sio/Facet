cmake_minimum_required(VERSION 3.22)

project(Facet
    VERSION 0.1.0
    DESCRIPTION "Design-system styles for Qt Quick Controls"
    LANGUAGES CXX)

# Facet targets Qt 6.12 LTS and newer.
set(FACET_QT_MINIMUM_VERSION 6.12 CACHE STRING "Minimum Qt version Facet builds against")

find_package(Qt6 ${FACET_QT_MINIMUM_VERSION} REQUIRED
    COMPONENTS Core Gui Qml Quick QuickControls2 QuickTemplates2)
if(FACET_BUILD_GALLERY OR NOT DEFINED FACET_BUILD_GALLERY)
    find_package(Qt6 ${FACET_QT_MINIMUM_VERSION} REQUIRED COMPONENTS GuiPrivate)
endif()

qt_standard_project_setup(REQUIRES 6.8)

# Put every QML module of this build in one tree, so qmllint, qmlls, qmlsc and
# the gallery all resolve `import Facet.Blueprint` the same way.
set(QT_QML_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/qml)
set(QT_QML_GENERATE_QMLLS_INI ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(FACET_BUILD_GALLERY "Build the gallery / screenshot application" ${PROJECT_IS_TOP_LEVEL})

add_subdirectory(src/Facet/Blueprint)

if(FACET_BUILD_GALLERY)
    add_subdirectory(examples/gallery)
endif()
