# Install rules: `cmake --install build --prefix <prefix>` produces
#
#   <prefix>/lib/libFacetBlueprint.so                 backing library
#   <prefix>/lib/cmake/Facet/FacetConfig.cmake        find_package(Facet)
#   <prefix>/qml/Facet/Blueprint/qmldir               QML module (plugin,
#   <prefix>/qml/Facet/Blueprint/*.qmltypes           qmldir, type info)
#
# Apps either link Facet::Blueprint (no import path needed: the QML files
# are compiled into the library's resources) or add <prefix>/qml to their
# QML import path and let the engine load the plugin.

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(FACET_INSTALL_QMLDIR "qml" CACHE STRING "QML module install directory, relative to the prefix")
set(FACET_INSTALL_CMAKEDIR "${CMAKE_INSTALL_LIBDIR}/cmake/Facet")

qt_query_qml_module(FacetBlueprint
    TARGET_PATH facet_blueprint_target_path
    PLUGIN_TARGET facet_blueprint_plugin
    QMLDIR facet_blueprint_qmldir
    TYPEINFO facet_blueprint_typeinfo
)
set(facet_blueprint_module_dir "${FACET_INSTALL_QMLDIR}/${facet_blueprint_target_path}")

# The plugin lives next to its qmldir and finds the backing library in lib/.
file(RELATIVE_PATH facet_plugin_to_lib
    "/prefix/${facet_blueprint_module_dir}" "/prefix/${CMAKE_INSTALL_LIBDIR}")
set_target_properties(${facet_blueprint_plugin} PROPERTIES
    INSTALL_RPATH "$ORIGIN/${facet_plugin_to_lib}")

install(TARGETS FacetBlueprint
    EXPORT FacetTargets
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(TARGETS ${facet_blueprint_plugin}
    EXPORT FacetTargets
    LIBRARY DESTINATION "${facet_blueprint_module_dir}"
    ARCHIVE DESTINATION "${facet_blueprint_module_dir}"
    RUNTIME DESTINATION "${facet_blueprint_module_dir}"
)
install(FILES "${facet_blueprint_qmldir}" "${facet_blueprint_typeinfo}"
    DESTINATION "${facet_blueprint_module_dir}")

install(EXPORT FacetTargets
    NAMESPACE Facet::
    DESTINATION ${FACET_INSTALL_CMAKEDIR}
)

file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/FacetConfig.cmake.in" [=[
@PACKAGE_INIT@
include(CMakeFindDependencyMacro)
find_dependency(Qt6 @FACET_QT_MINIMUM_VERSION@ COMPONENTS Core Gui Qml Quick QuickControls2 QuickTemplates2)
include("${CMAKE_CURRENT_LIST_DIR}/FacetTargets.cmake")
set_and_check(FACET_QML_IMPORT_PATH "@PACKAGE_FACET_INSTALL_QMLDIR@")
check_required_components(Facet)
]=])
configure_package_config_file(
    "${CMAKE_CURRENT_BINARY_DIR}/FacetConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/FacetConfig.cmake"
    INSTALL_DESTINATION ${FACET_INSTALL_CMAKEDIR}
    PATH_VARS FACET_INSTALL_QMLDIR
)
write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/FacetConfigVersion.cmake"
    COMPATIBILITY SameMinorVersion
)
install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/FacetConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/FacetConfigVersion.cmake"
    DESTINATION ${FACET_INSTALL_CMAKEDIR}
)
