cmake_minimum_required(VERSION 3.22)

project(Facet
    VERSION 0.1.0
    DESCRIPTION "Design-system styles for Qt Quick Controls"
    LANGUAGES CXX)

# Facet targets Qt 6.12 LTS and newer.
set(FACET_QT_MINIMUM_VERSION 6.12 CACHE STRING "Minimum Qt version Facet builds against")

option(FACET_BUILD_EXAMPLES "Build the gallery and the examples" ${PROJECT_IS_TOP_LEVEL})
option(FACET_INSTALL "Generate install rules and a FacetConfig.cmake package" ${PROJECT_IS_TOP_LEVEL})
option(FACET_BUILD_TESTS "Build the tests (run them with ctest)" ${PROJECT_IS_TOP_LEVEL})

find_package(Qt6 ${FACET_QT_MINIMUM_VERSION} REQUIRED
    COMPONENTS Core Gui Qml Quick QuickControls2 QuickTemplates2)
if(FACET_BUILD_EXAMPLES)
    # The gallery's headless screenshot mode uses QRhi.
    find_package(Qt6 ${FACET_QT_MINIMUM_VERSION} REQUIRED COMPONENTS GuiPrivate)
endif()

qt_standard_project_setup(REQUIRES 6.8)

# Put every QML module of this build in one tree, so qmllint, qmlls, qmlsc and
# the gallery all resolve `import Facet.Blueprint` the same way. A parent
# project that already chose a QML output directory keeps its choice.
if(NOT QT_QML_OUTPUT_DIRECTORY)
    set(QT_QML_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/qml)
endif()
if(PROJECT_IS_TOP_LEVEL)
    set(QT_QML_GENERATE_QMLLS_INI ON)
    set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
endif()

add_subdirectory(src/Facet/Blueprint)
add_subdirectory(src/Facet/Ant)

if(FACET_BUILD_EXAMPLES)
    add_subdirectory(examples/gallery)
    add_subdirectory(examples/hello)
    add_subdirectory(examples/hello-ant)
endif()

if(FACET_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

if(FACET_INSTALL)
    include(cmake/FacetInstall.cmake)
endif()
