# find_package(SketchUpCppAPI [COMPONENTS <sketchup versions>...])
#
# Defines an INTERFACE IMPORTED target SketchUpCppAPI::<version> for every supported SketchUp version
# whose Ruby is available for this platform, and lists them in SketchUpCppAPI_AVAILABLE_VERSIONS.

include(${CMAKE_CURRENT_LIST_DIR}/SketchUpCppAPIVersions.cmake)

get_filename_component(_SKETCHUP_CPP_API_PREFIX "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)

if(NOT DEFINED SketchUpCppAPI_AVAILABLE_VERSIONS)
	set(SketchUpCppAPI_AVAILABLE_VERSIONS "")
	foreach(_VERSION ${SKETCHUP_CPP_API_VERSIONS})
		sketchup_cpp_api_add_target(${_VERSION} ${_SKETCHUP_CPP_API_PREFIX}/include install ${_SKETCHUP_CPP_API_PREFIX}/ruby)
		if(TARGET SketchUpCppAPI::${_VERSION})
			list(APPEND SketchUpCppAPI_AVAILABLE_VERSIONS ${_VERSION})
		endif()
	endforeach()
endif()

foreach(_COMPONENT ${SketchUpCppAPI_FIND_COMPONENTS})
	if(_COMPONENT IN_LIST SketchUpCppAPI_AVAILABLE_VERSIONS)
		set(SketchUpCppAPI_${_COMPONENT}_FOUND TRUE)
	else()
		set(SketchUpCppAPI_${_COMPONENT}_FOUND FALSE)
	endif()
endforeach()

foreach(_COMPONENT ${SketchUpCppAPI_FIND_COMPONENTS})
	if(SketchUpCppAPI_FIND_REQUIRED_${_COMPONENT} AND NOT SketchUpCppAPI_${_COMPONENT}_FOUND)
		set(SketchUpCppAPI_FOUND FALSE)
		set(SketchUpCppAPI_NOT_FOUND_MESSAGE "SketchUp version ${_COMPONENT} is not available (available: ${SketchUpCppAPI_AVAILABLE_VERSIONS})")
	endif()
endforeach()
