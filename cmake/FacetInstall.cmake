# Install rules: `cmake --install build --prefix <prefix>` produces
#
#   <prefix>/lib/libFacetBlueprint.so, libFacetAnt.so  backing libraries
#   <prefix>/lib/cmake/Facet/FacetConfig.cmake         find_package(Facet)
#   <prefix>/qml/Facet/{Blueprint,Ant}/qmldir          QML modules (plugin,
#   <prefix>/qml/Facet/{Blueprint,Ant}/*.qmltypes      qmldir, type info)
#
# Apps either link Facet::Blueprint / Facet::Ant (no import path needed: the QML files
# are compiled into the library's resources) or add <prefix>/qml to their
# QML import path and let the engine load the plugin.

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(FACET_INSTALL_QMLDIR "qml" CACHE STRING "QML module install directory, relative to the prefix")
set(FACET_INSTALL_CMAKEDIR "${CMAKE_INSTALL_LIBDIR}/cmake/Facet")

# Installs one Facet QML module: backing library, plugin, qmldir, type info.
function(facet_install_qml_module target)
    qt_query_qml_module(${target}
        TARGET_PATH target_path
        PLUGIN_TARGET plugin_target
        QMLDIR module_qmldir
        TYPEINFO module_typeinfo
    )
    set(module_dir "${FACET_INSTALL_QMLDIR}/${target_path}")

    # The plugin lives next to its qmldir and finds the backing library in lib/.
    file(RELATIVE_PATH plugin_to_lib "/prefix/${module_dir}" "/prefix/${CMAKE_INSTALL_LIBDIR}")
    set_target_properties(${plugin_target} PROPERTIES INSTALL_RPATH "$ORIGIN/${plugin_to_lib}")

    install(TARGETS ${target}
        EXPORT FacetTargets
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
    install(TARGETS ${plugin_target}
        EXPORT FacetTargets
        LIBRARY DESTINATION "${module_dir}"
        ARCHIVE DESTINATION "${module_dir}"
        RUNTIME DESTINATION "${module_dir}"
    )
    install(FILES "${module_qmldir}" "${module_typeinfo}" DESTINATION "${module_dir}")
endfunction()

facet_install_qml_module(FacetBlueprint)
facet_install_qml_module(FacetAnt)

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
