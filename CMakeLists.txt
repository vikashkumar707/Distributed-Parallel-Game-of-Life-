cmake_minimum_required(VERSION 3.16)
project(GameOfLifeMPI LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(ENABLE_DEBUG "Enable debug logging" OFF)
option(ENABLE_GUI "Enable SFML GUI rendering" OFF)

find_package(Eigen3 3.3 REQUIRED NO_MODULE)
find_package(MPI REQUIRED)

# Collect core sources
set(SOURCES
    src/main.cpp
    src/GameOfLife.cpp
    src/LocalGameOfLife.cpp
)

# Add GUI source if enabled
if (ENABLE_GUI)
    list(APPEND SOURCES src/GameOfLifeUI.cpp)
endif()

# Create executable
add_executable(game_of_life ${SOURCES})

# Include headers
target_include_directories(game_of_life PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)

# Conditionally link SFML and define ENABLE_GUI
if (ENABLE_GUI)
    include(FetchContent)
    FetchContent_Declare(SFML
        GIT_REPOSITORY https://github.com/SFML/SFML.git
        GIT_TAG 3.0.1
        GIT_SHALLOW ON
        EXCLUDE_FROM_ALL
        SYSTEM)
    FetchContent_MakeAvailable(SFML)

    target_link_libraries(game_of_life PRIVATE sfml-graphics sfml-window sfml-system)
    target_compile_definitions(game_of_life PRIVATE ENABLE_GUI)
endif()

# Link always-needed libs
target_link_libraries(game_of_life PRIVATE Eigen3::Eigen MPI::MPI_CXX)
