cmake_minimum_required(VERSION 3.30)

project(SketchUpCppAPI LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT WIN32 AND NOT APPLE)
	message(FATAL_ERROR "Only Windows and macOS are supported")
endif()

enable_testing()

add_subdirectory(tests)
