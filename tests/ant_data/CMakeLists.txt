# QML tests of the Facet.Ant data and navigation extras (Table sorting,
# filters and pagination, Pagination options, editable card tabs, checkable
# trees), run headless with the Facet.Ant style.
qt_add_executable(tst_ant_data tst_ant_data.cpp)

target_compile_definitions(tst_ant_data PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_ant_data PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetAnt)

add_test(NAME ant_data COMMAND tst_ant_data)
set_tests_properties(ant_data PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
