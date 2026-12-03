# Expected SketchUp -> Ruby mapping, kept independent of the library's own table.
set(EXPECTED_RUBY_2021 2 7)
set(EXPECTED_RUBY_2022 2 7)
set(EXPECTED_RUBY_2023 2 7)
set(EXPECTED_RUBY_2024 3 2)
set(EXPECTED_RUBY_2025 3 2)
set(EXPECTED_RUBY_2026 3 2)
set(EXPECTED_RUBY_2027 3 4)

function(sketchup_cpp_api_test_warnings target)
	if(MSVC)
		target_compile_options(${target} PRIVATE /W4 /WX)
	else()
		target_compile_options(${target} PRIVATE -Wall -Wextra -Wpedantic -Werror)
	endif()
endfunction()

foreach(VERSION 2021 2022 2023 2024 2025 2026 2027)
	if(NOT TARGET SketchUpCppAPI::${VERSION})
		message(STATUS "SketchUpCppAPI::${VERSION} unavailable on this platform; skipping test_inclusion_${VERSION}")
		continue()
	endif()
	list(GET EXPECTED_RUBY_${VERSION} 0 RUBY_MAJOR)
	list(GET EXPECTED_RUBY_${VERSION} 1 RUBY_MINOR)
	set(TARGET test_inclusion_${VERSION})
	add_library(${TARGET} MODULE compile/test_inclusion.cpp)
	target_link_libraries(${TARGET} PRIVATE SketchUpCppAPI::${VERSION})
	target_compile_definitions(${TARGET} PRIVATE
		EXPECTED_SKETCHUP_VERSION=${VERSION}
		EXPECTED_RUBY_MAJOR=${RUBY_MAJOR}
		EXPECTED_RUBY_MINOR=${RUBY_MINOR}
	)
	set_target_properties(${TARGET} PROPERTIES FOLDER tests/compile)
	sketchup_cpp_api_test_warnings(${TARGET})
endforeach()

add_test(NAME test_find_package
	COMMAND ${CMAKE_COMMAND}
		-DBUILD_DIR=${CMAKE_BINARY_DIR}
		-DCONFIG=$<CONFIG>
		-DWORK_DIR=${CMAKE_CURRENT_BINARY_DIR}/find_package
		-DCONSUMER_SOURCE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/find_package
		-DTEST_SOURCE=${CMAKE_CURRENT_SOURCE_DIR}/compile/test_inclusion.cpp
		-DGENERATOR=${CMAKE_GENERATOR}
		-DCXX_COMPILER=${CMAKE_CXX_COMPILER}
		"-DEXTRA_CONSUMER_ARGS=-DCMAKE_OSX_ARCHITECTURES=${CMAKE_OSX_ARCHITECTURES}"
		-P ${CMAKE_CURRENT_SOURCE_DIR}/find_package/run.cmake
)
