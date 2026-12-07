# QML tests of the Facet.Ant overlays (Popover / Popconfirm triggers and
# placement), run headless with the Facet.Ant style.
qt_add_executable(tst_ant_overlays tst_ant_overlays.cpp)

target_compile_definitions(tst_ant_overlays PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_ant_overlays PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetAnt)

add_test(NAME ant_overlays COMMAND tst_ant_overlays)
set_tests_properties(ant_overlays PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
