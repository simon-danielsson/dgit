#!/usr/bin/env bash

DIR_ROOT="$(dirname "$(readlink -f "$0")")"; cd "$DIR_ROOT"

if [ ! -d "$HOME/.local/bin" ]; then
    mkdir -p $HOME/.local/bin && \
        printf "Info: a new folder '\$HOME/.local/bin' was created.\n" \
        printf "Be sure to add it to your bin path (see README.md).\n"
fi

# put this in your .bashrc permanently if you have not already
export PATH="$HOME/.local/bin:$PATH"

command rm ./bin/*

BIN_DIR="bin"
BIN_LATEST=""

time ./nob release -n -v

case "$(uname -s)" in
    Darwin)
        BIN_LATEST=$(find "$BIN_DIR" -maxdepth 1 -type f -exec stat -f '%m %N' {} + \
                 | sort -rn | head -n1 | cut -d' ' -f2-)
        ;;
    *)
        BIN_LATEST=$(find "$BIN_DIR" -maxdepth 1 -type f -printf '%T@ %p\n' \
                 | sort -rn | head -n1 | cut -d' ' -f2-)
        ;;
esac

command rm $HOME/.local/bin/dgit 2>/dev/null
cp $BIN_LATEST $HOME/.local/bin/dgit

printf "\ndgit has been successfully installed!\n"
