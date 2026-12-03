# Installs the build tree, then configures and builds a consumer project against it with find_package.
macro(run)
	execute_process(COMMAND ${ARGN} RESULT_VARIABLE _result)
	if(NOT _result EQUAL 0)
		message(FATAL_ERROR "Command failed: ${ARGN}")
	endif()
endmacro()

set(INSTALL_PREFIX ${WORK_DIR}/install)
set(CONSUMER_BUILD_DIR ${WORK_DIR}/consumer)
file(REMOVE_RECURSE ${WORK_DIR})

set(CONFIG_ARGS "")
set(BUILD_TYPE_ARGS "")
if(CONFIG)
	set(CONFIG_ARGS --config ${CONFIG})
	set(BUILD_TYPE_ARGS -DCMAKE_BUILD_TYPE=${CONFIG})
endif()

run(${CMAKE_COMMAND} --install ${BUILD_DIR} --prefix ${INSTALL_PREFIX} ${CONFIG_ARGS})
run(${CMAKE_COMMAND} -S ${CONSUMER_SOURCE_DIR} -B ${CONSUMER_BUILD_DIR} -G ${GENERATOR}
	-DCMAKE_CXX_COMPILER=${CXX_COMPILER}
	-DCMAKE_PREFIX_PATH=${INSTALL_PREFIX}
	-DTEST_SOURCE=${TEST_SOURCE}
	${BUILD_TYPE_ARGS}
	${EXTRA_CONSUMER_ARGS})
run(${CMAKE_COMMAND} --build ${CONSUMER_BUILD_DIR} ${CONFIG_ARGS})
