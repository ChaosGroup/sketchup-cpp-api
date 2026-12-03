cmake_minimum_required(VERSION 3.30)
project(SketchUpCppAPIConsumer LANGUAGES CXX)

find_package(SketchUpCppAPI 2 REQUIRED)

if(NOT SketchUpCppAPI_AVAILABLE_VERSIONS)
	message(FATAL_ERROR "SketchUpCppAPI exposes no versions")
endif()

foreach(VERSION ${SketchUpCppAPI_AVAILABLE_VERSIONS})
	sketchup_cpp_api_ruby_version(${VERSION} RUBY_VERSION)
	string(REPLACE "." ";" RUBY_VERSION_PARTS ${RUBY_VERSION})
	list(GET RUBY_VERSION_PARTS 0 RUBY_MAJOR)
	list(GET RUBY_VERSION_PARTS 1 RUBY_MINOR)
	add_library(consumer_${VERSION} MODULE ${TEST_SOURCE})
	target_link_libraries(consumer_${VERSION} PRIVATE SketchUpCppAPI::${VERSION})
	target_compile_definitions(consumer_${VERSION} PRIVATE
		EXPECTED_SKETCHUP_VERSION=${VERSION}
		EXPECTED_RUBY_MAJOR=${RUBY_MAJOR}
		EXPECTED_RUBY_MINOR=${RUBY_MINOR}
	)
endforeach()

# COMPONENTS selects specific versions.
find_package(SketchUpCppAPI 2 REQUIRED COMPONENTS 2026)
