# QML tests of the Facet.Ant Select, AutoComplete and Cascader components and
# the Switch / Slider extras, run headless with the Facet.Ant style.
qt_add_executable(tst_ant_select tst_ant_select.cpp)

target_compile_definitions(tst_ant_select PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_ant_select PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetAnt)

add_test(NAME ant_select COMMAND tst_ant_select)
set_tests_properties(ant_select PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
