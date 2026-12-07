# The smallest app using Facet.Ant. See README.md, "Ant Design".
qt_add_executable(facet-hello-ant main.cpp)

qt_add_qml_module(facet-hello-ant
    URI HelloAnt
    QML_FILES Main.qml
)

target_link_libraries(facet-hello-ant PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Ant)
