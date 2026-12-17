# 🖤 PICXY Dock — floating macOS-inspired dock (first generation)
cmake_minimum_required(VERSION 3.16)
project(picxy-dock LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick)
find_package(LayerShellQt REQUIRED)

add_executable(picxy-dock
    main.cpp
    ../common/app-model.cpp
    ../common/app-model.h
    qml/qml.qrc
)

target_include_directories(picxy-dock PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/..)

target_link_libraries(picxy-dock PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    LayerShellQt::Interface
)

install(TARGETS picxy-dock RUNTIME DESTINATION bin)
