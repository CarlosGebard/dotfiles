cmake_minimum_required(VERSION 3.21)

project(soloist_qml_demo VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Network Quick WebSockets)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(soloist-qml-demo
    main.cpp
    soloistclient.cpp
    soloistclient.h
)

qt_add_qml_module(soloist-qml-demo
    URI SoloistDemo
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(soloist-qml-demo
    PRIVATE Qt6::Network Qt6::Quick Qt6::WebSockets
)

include(GNUInstallDirs)
install(TARGETS soloist-qml-demo
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)
