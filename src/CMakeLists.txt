cmake_minimum_required(VERSION 3.16)
project(glpkwrap C)

find_path(GLPK_INCLUDE_DIR
    NAMES glpk.h
    REQUIRED
)

find_library(GLPK_LIBRARY
    NAMES glpk
    REQUIRED
)

add_library(glpkwrap SHARED glpk_aio.c)

target_include_directories(glpkwrap PRIVATE ${GLPK_INCLUDE_DIR})
target_link_libraries(glpkwrap PRIVATE ${GLPK_LIBRARY})
