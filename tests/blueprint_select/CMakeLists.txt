# QML tests of the Facet.Blueprint Select family (TagInput, Select, Suggest,
# MultiSelect, Omnibar), run headless with the Facet.Blueprint style.
qt_add_executable(tst_blueprint_select tst_blueprint_select.cpp)

target_compile_definitions(tst_blueprint_select PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_blueprint_select PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetBlueprint)

add_test(NAME blueprint_select COMMAND tst_blueprint_select)
set_tests_properties(blueprint_select PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
