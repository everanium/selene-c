# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.

cmake_minimum_required(VERSION 3.16)
project(selene VERSION 0.1.0 LANGUAGES C ASM)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

set(SELENE_C_SRCS
    constants.c
    cpu.c
    cpu_amd64.c
    cpu_arm64.c
    cpu_other.c
    selene_purec.c
    selene_amd64.c
    selene_arm64.c
    selene_other.c
)

if(MSVC)
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64")
        enable_language(ASM_MASM)
        set(SELENE_ASM_SRCS msvc/selene_amd64.asm)
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64")
        enable_language(ASM_MARMASM)
        set(SELENE_ASM_SRCS msvc/selene_arm64.asm)
    else()
        set(SELENE_ASM_SRCS "")
    endif()
else()
    set(SELENE_ASM_SRCS
        selene_amd64.S
        selene_arm64.S
    )
    set_source_files_properties(${SELENE_ASM_SRCS} PROPERTIES LANGUAGE C)
    if(CMAKE_C_COMPILER_ID MATCHES "Clang" AND NOT APPLE AND CMAKE_C_COMPILER_VERSION VERSION_LESS 7.0)
        add_compile_options(-fno-integrated-as)
    endif()
endif()

add_library(selene_static STATIC ${SELENE_C_SRCS} ${SELENE_ASM_SRCS})
set_target_properties(selene_static PROPERTIES
    OUTPUT_NAME selene
    POSITION_INDEPENDENT_CODE ON
    C_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON
)
target_include_directories(selene_static PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

add_library(selene_shared SHARED ${SELENE_C_SRCS} ${SELENE_ASM_SRCS})
set_target_properties(selene_shared PROPERTIES
    OUTPUT_NAME selene
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
    C_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON
)
target_compile_definitions(selene_shared PRIVATE SELENE_SHARED_EXPORTS)
target_include_directories(selene_shared PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

if(WIN32)
    target_link_libraries(selene_static PUBLIC bcrypt)
    target_link_libraries(selene_shared PRIVATE bcrypt)
endif()

if(UNIX AND NOT APPLE)
    target_link_options(selene_shared PRIVATE "-Wl,-z,relro,-z,now,-z,noexecstack")
endif()

if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    include(CheckCCompilerFlag)
    set(SELENE_WARN_FLAGS
        -Wpedantic -Wall -Wextra -Wconversion -Wsign-conversion -Wshadow -Wvla
        -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition
        -Wcast-qual -Wcast-align -Wundef -Wformat=2
        -fstrict-aliasing -Wstrict-aliasing=2 -fvisibility=hidden -Werror
    )
    set(SELENE_CFI_FLAGS "")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64")
        check_c_compiler_flag("-fcf-protection=full" SELENE_HAS_CF_PROTECTION)
        if(SELENE_HAS_CF_PROTECTION)
            list(APPEND SELENE_WARN_FLAGS "-fcf-protection=full")
            list(APPEND SELENE_CFI_FLAGS "-fcf-protection=full")
        endif()
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64")
        check_c_compiler_flag("-mbranch-protection=standard" SELENE_HAS_BRANCH_PROTECTION)
        if(SELENE_HAS_BRANCH_PROTECTION)
            list(APPEND SELENE_WARN_FLAGS "-mbranch-protection=standard")
            list(APPEND SELENE_CFI_FLAGS "-mbranch-protection=standard")
        endif()
    endif()
    target_compile_options(selene_static PRIVATE ${SELENE_WARN_FLAGS})
    target_compile_options(selene_shared PRIVATE ${SELENE_WARN_FLAGS})
    target_link_options(selene_shared PRIVATE -fvisibility=hidden ${SELENE_CFI_FLAGS})
endif()

enable_testing()
find_package(Threads REQUIRED)

add_executable(selene_test selene_test.c)
target_link_libraries(selene_test PRIVATE selene_static Threads::Threads)
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(selene_test PRIVATE ${SELENE_WARN_FLAGS})
endif()
add_test(NAME selene_test COMMAND selene_test)

add_executable(selene_zeroize_test selene_zeroize_test.c)
target_link_libraries(selene_zeroize_test PRIVATE selene_static)
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(selene_zeroize_test PRIVATE ${SELENE_WARN_FLAGS})
endif()
add_test(NAME selene_zeroize_test COMMAND selene_zeroize_test)
