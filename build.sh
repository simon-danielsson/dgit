#!/usr/bin/env bash

DIR_ROOT="$(dirname "$(readlink -f "$0")")"; cd "$DIR_ROOT"
BUILD_SCRIPT_NAME="$(basename "$0")"

# environment variables -------------------------------------------------------

BUILD_TYPE="debug"
RUN_AFTER_COMPILE=true
ARG_VERBOSE=false
COMPILER="ldc2"

compilation_flags_constant=(
    "-Jstatic"
    "-w"
)

compilation_flags_debug=(
    "-d-debug"
    "-fsanitize=address"
    "--d-version=debug"
)

compilation_flags_release=(
    "-O3"
    "--release"
    "--d-version=release"
)

compilation_flags_test=(
    "--unittest"
    "--main"
    "-fsanitize=address"
    "--d-version=test"
)

PROJ_NAME="$(basename "$(pwd)")"
BIN_DIR="bin"

GIT_HASH="(none)"; GIT_TAG="(none)"

if commit=$(git rev-parse --short=7 HEAD 2>/dev/null); then
    GIT_HASH="${commit}"
fi

if tag=$(git describe --tags --abbrev=0 2>/dev/null); then
    GIT_TAG="${tag}"
fi

# helper functions ------------------------------------------------------------

log_details() {
    if [ $ARG_VERBOSE = true ]; then
        echo "$1"
    fi
}

help() {
    echo "Usage: $BUILD_SCRIPT_NAME [options|commands]"
    echo "Execute without options to compile and run a standard build."
    echo "Program arguments are passed after a divider '--'."
    echo ""
    echo "Commands:"
    echo "(none)               Build with standard+debug flags."
    echo "release              Build with standard+release flags."
    echo "test                 Build with standard+test flags (--unittest)."
    echo ""
    echo "Options:"
    echo "-n, --no-run         Don't run program after build."
    echo "-v, --verbose        Enable verbose build details."
    echo "-h, --help           Display help."
}

# capture arguments -----------------------------------------------------------

PASS_THROUGH_ARGS=()
arg_idx=0
for arg in "$@"
do
    case "$arg" in
        --)
            # capture everything after this index
            ((idx++))
            PASS_THROUGH_ARGS=("${@:$((idx+1))}")
            break
            ;;

        release)
            BUILD_TYPE="release"
            compilation_flags_constant+=" ${compilation_flags_release[*]}"
            ;;

        test)
            BUILD_TYPE="test"
            compilation_flags_constant+=" ${compilation_flags_test[*]}"
            ;;

        -v|--verbose) ARG_VERBOSE=true ;;
        -h|--help) help; exit ;;
        -n|--no-run) RUN_AFTER_COMPILE=false ;;
    esac
    ((idx++))
done

if [[ "$BUILD_TYPE" == "debug" ]]; then
    compilation_flags_constant+=" ${compilation_flags_debug[*]}"
fi

# create directories ----------------------------------------------------------

mkdir -p $BIN_DIR; mkdir -p "static"

# generate files with environment variables in /static ------------------------

echo "${PROJ_NAME}" > "static/_env_projName.txt"
echo "${GIT_HASH}" > "static/_env_gitHash.txt"
echo "${GIT_TAG}" > "static/_env_gitTag.txt"
echo "${BUILD_TYPE}" > "static/_env_buildType.txt"

# collect source files in /src ------------------------------------------------

shopt -s nullglob; declare -a src_files=()
while IFS= read -r -d '' dir; do
    src_files+=("${dir}/*.d")
done < <(find src -type d -print0)

# compile and cleanup ---------------------------------------------------------

BIN_NAME="${PROJ_NAME}-${BUILD_TYPE}-${GIT_TAG}-${GIT_HASH}"

if [ $ARG_VERBOSE = true ]; then
    echo "----------------------------------------------------"
    echo "source files : ${src_files[@]}"
    echo "build type   : $BUILD_TYPE"
    echo "bin name     : $BIN_NAME"
    echo "compiler     : $COMPILER"
    echo "flags        : ${compilation_flags_constant[*]}"
    echo "----------------------------------------------------"
fi

$COMPILER ${compilation_flags_constant[*]} --of="$BIN_DIR/$BIN_NAME" ${src_files[*]}

COMPILER_RETURN=$?

command rm -f "./${BIN_DIR}"/*.o

# run -------------------------------------------------------------------------

if [[ $RUN_AFTER_COMPILE == true && $COMPILER_RETURN == "0" ]]; then
    ./"$BIN_DIR"/"$BIN_NAME" "${PASS_THROUGH_ARGS[@]}"
fi

