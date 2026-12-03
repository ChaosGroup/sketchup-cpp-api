cmake_minimum_required(VERSION 3.30)

project(SketchUpCppAPI VERSION 2.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set_property(GLOBAL PROPERTY USE_FOLDERS ON)

if(NOT WIN32 AND NOT APPLE)
	message(FATAL_ERROR "Only Windows and macOS are supported")
endif()

include(cmake/SketchUpCppAPIVersions.cmake)
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(RUBY_THIRD_PARTY ${CMAKE_CURRENT_SOURCE_DIR}/third_party/ruby-c-extension-examples/ThirdParty)
if(NOT EXISTS ${RUBY_THIRD_PARTY})
	message(FATAL_ERROR "Submodules missing. Run: git submodule update --init --recursive")
endif()

set(RUBY_VERSIONS "")
foreach(VERSION ${SKETCHUP_CPP_API_VERSIONS})
	sketchup_cpp_api_add_target(${VERSION} ${CMAKE_CURRENT_SOURCE_DIR}/include source ${RUBY_THIRD_PARTY})
	if(TARGET SketchUpCppAPI::${VERSION})
		sketchup_cpp_api_ruby_version(${VERSION} RUBY_VERSION)
		list(APPEND RUBY_VERSIONS ${RUBY_VERSION})
	else()
		message(STATUS "SketchUp ${VERSION}: Ruby not available for this platform/architecture")
	endif()
endforeach()
list(REMOVE_DUPLICATES RUBY_VERSIONS)

# --- Install ---

install(DIRECTORY include/SketchUpCppAPI DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

if(WIN32)
	set(PLATFORM win)
else()
	set(PLATFORM mac)
endif()
foreach(RUBY_VERSION ${RUBY_VERSIONS})
	sketchup_cpp_api_ruby_paths(source ${RUBY_THIRD_PARTY} ${RUBY_VERSION} RUBY_INCLUDE RUBY_LIB)
	install(DIRECTORY ${RUBY_INCLUDE}/ DESTINATION ruby/${RUBY_VERSION}/${PLATFORM}/include)
	if(WIN32)
		install(FILES ${RUBY_LIB} DESTINATION ruby/${RUBY_VERSION}/${PLATFORM}/lib)
	else()
		install(DIRECTORY ${RUBY_LIB} DESTINATION ruby/${RUBY_VERSION}/${PLATFORM}/lib)
	endif()
endforeach()

set(CONFIG_INSTALL_DIR ${CMAKE_INSTALL_LIBDIR}/cmake/SketchUpCppAPI)
write_basic_package_version_file(${CMAKE_CURRENT_BINARY_DIR}/SketchUpCppAPIConfigVersion.cmake
	COMPATIBILITY SameMajorVersion
	ARCH_INDEPENDENT
)
install(FILES
	cmake/SketchUpCppAPIConfig.cmake
	cmake/SketchUpCppAPIVersions.cmake
	${CMAKE_CURRENT_BINARY_DIR}/SketchUpCppAPIConfigVersion.cmake
	DESTINATION ${CONFIG_INSTALL_DIR}
)

enable_testing()
add_subdirectory(tests)
