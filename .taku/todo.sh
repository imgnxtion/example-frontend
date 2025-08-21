#!/bin/zsh
# shellcheck disable=all

# This script scans for TODO comments in the codebase and updates todo.txt and done.txt accordingly.

root=$(git rev-parse --show-toplevel)

pushd "$root/.taku" >/dev/null || {
    echo "Fatal Error: could not find .taku directory." >&2
    exit 1
}

# Assert that tmp files exist
{
    touch todo.txt todo.tmp done.txt done.tmp
    } || {
    echo "Fatal Error: could not create temporary files." >&2
    exit 1
}

# Check if ripgrep (rg) is installed
if ! command -v rg &>/dev/null; then
    echo "Warning: ripgrep (rg) is not installed or not in PATH." >&2
    # Fallback to grep if ripgrep is unavailable
    grep -r --exclude-dir=node_modules --exclude=todo.txt --exclude=done.txt "TODO:" $root | grep -vE "grep|--exclude-dir" > todo.tmp
else
    # Use ripgrep to find TODOs, excluding unwanted files and directories
    rg -p --no-ignore \
    --glob '!node_modules/*' \
    --glob '!todo.txt' \
    --glob '!done.txt' \
    --glob '!scripts/todo.sh' \
    "TODO:" $root | tee todo.tmp
fi


# Update done.txt by removing entries that are no longer in the codebase
if [ -s done.txt ]; then
    if ! grep -vFf todo.tmp done.txt > done.tmp; then
        echo "Error: Failed to update done.txt" >&2
        exit 1
    fi
fi

mv done.tmp done.txt

# Now strip ANSI escape codes for the final todo.txt (plain text)
sed 's/\x1b\[[0-9;]*m//g' todo.tmp > todo.txt
