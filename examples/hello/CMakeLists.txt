# The smallest app using Facet.Blueprint. See README.md, "Add Facet to your CMake project", and docs/blueprint.md.
qt_add_executable(facet-hello main.cpp)

qt_add_qml_module(facet-hello
    URI Hello
    QML_FILES Main.qml
)

target_link_libraries(facet-hello PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Blueprint)
