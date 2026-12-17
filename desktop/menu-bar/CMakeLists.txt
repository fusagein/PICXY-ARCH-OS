# 🖤 PICXY Menu Bar — first generation
cmake_minimum_required(VERSION 3.16)
project(picxy-menubar LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick)
find_package(LayerShellQt REQUIRED)

add_executable(picxy-menubar
    main.cpp
    ../common/app-model.cpp
    ../common/app-model.h
    qml/qml.qrc
)

target_include_directories(picxy-menubar PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/..)

target_link_libraries(picxy-menubar PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    LayerShellQt::Interface
)

install(TARGETS picxy-menubar RUNTIME DESTINATION bin)
