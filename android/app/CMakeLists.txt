cmake_minimum_required(VERSION 3.12)
project(go_backend)

if(${ANDROID_ABI} STREQUAL "armeabi-v7a")
  file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/dummy.cpp "")
  file(GLOB_RECURSE BACKEND_SOURCE_FILES "${CMAKE_SOURCE_DIR}/../../backend/*.go" "${CMAKE_SOURCE_DIR}/../../backend/*.graphql")
  add_library(backend SHARED ${CMAKE_CURRENT_BINARY_DIR}/dummy.cpp ${BACKEND_SOURCE_FILES})
  set_source_files_properties(${BACKEND_SOURCE_FILES} PROPERTIES HEADER_FILE_ONLY TRUE)
  return()
elseif(${ANDROID_ABI} STREQUAL "arm64-v8a")
  set(GOARCH "arm64")
elseif(${ANDROID_ABI} STREQUAL "x86")
  set(GOARCH "386")
elseif(${ANDROID_ABI} STREQUAL "x86_64")
  set(GOARCH "amd64")
else()
  set(GOARCH "arm64")
endif()

file(GLOB_RECURSE BACKEND_SOURCE_FILES CONFIGURE_DEPENDS
  "${CMAKE_SOURCE_DIR}/../../backend/*.go"
  "${CMAKE_SOURCE_DIR}/../../backend/*.graphql"
  "${CMAKE_SOURCE_DIR}/../../backend/go.mod"
  "${CMAKE_SOURCE_DIR}/../../backend/go.sum"
)
add_custom_command(
  OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/dummy.cpp"
  COMMAND ${CMAKE_COMMAND} -E touch "${CMAKE_CURRENT_BINARY_DIR}/dummy.cpp"
  DEPENDS ${BACKEND_SOURCE_FILES}
)
add_library(backend SHARED "${CMAKE_CURRENT_BINARY_DIR}/dummy.cpp")
set(CGO_FLAGS "--target=${CMAKE_C_COMPILER_TARGET} --sysroot=${CMAKE_SYSROOT} ${CMAKE_C_FLAGS}")
set(CGO_LDFLAGS "--target=${CMAKE_C_COMPILER_TARGET} --sysroot=${CMAKE_SYSROOT} ${CMAKE_SHARED_LINKER_FLAGS}")

set(GO_LDFLAGS "")
if(NOT CMAKE_BUILD_TYPE STREQUAL "Debug")
  set(GO_LDFLAGS "-ldflags=-s -w")
endif()

add_custom_command(
    TARGET backend POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E env
            "CGO_ENABLED=1"
            "GOOS=android"
            "GOARCH=${GOARCH}"
            "CC=${CMAKE_C_COMPILER}"
            "CGO_CFLAGS=${CGO_FLAGS}"
            "CGO_LDFLAGS=${CGO_LDFLAGS}"
            go build -buildmode=c-shared -buildvcs=false -trimpath ${GO_LDFLAGS} -o $<TARGET_FILE:backend> .
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}/../../backend
)
