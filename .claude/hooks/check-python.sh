#!/bin/sh
# SessionStart hook: warn the session when the Python that would build the
# Loris module is older than LORIS_PYTHON_MIN. Below the floor, CMake only
# warns and builds without the module, so ctest runs one test fewer and every
# remaining test passes; this makes that visible before any work starts.
#
# The preset builds against ${sourceDir}/.venv, so that is the interpreter
# that matters. python3 on PATH is checked only when there is no .venv yet,
# because it is what the venv would be created from (see CLAUDE.md).
# Prints nothing when all is well.

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"

min=$(sed -n 's/^set(LORIS_PYTHON_MIN \([0-9][0-9.]*\)).*/\1/p' "$root/CMakeLists.txt")
[ -n "$min" ] || exit 0 # not the Loris tree, or the floor moved: say nothing

# True if the interpreter $1 runs and is at least $min.
recent() {
    "$1" -c "import sys; sys.exit(sys.version_info[:2] < tuple(int(x) for x in '$min'.split('.')))" 2>/dev/null
}

describe() {
    printf '%s (%s)' "$1" "$("$1" --version 2>&1 | head -n 1)"
}

msg=""
venv="$root/.venv/bin/python"
if [ -x "$venv" ]; then
    if ! recent "$venv"; then
        msg="The project venv is older than Python $min: $(describe "$venv"). CMake will skip the Python module and run_pytest will silently disappear from ctest. Recreate .venv with Python $min or later (see CLAUDE.md, Build and test) and tell Kelly before building."
    fi
else
    py=$(command -v python3)
    if [ -z "$py" ]; then
        msg="No .venv in this checkout and no python3 on PATH. The Python module needs Python $min or later; see CLAUDE.md, Build and test, and ask Kelly before building."
    elif ! recent "$py"; then
        msg="No .venv in this checkout, and python3 on PATH is older than $min: $(describe "$py"). A venv made from it cannot build the Python module. Find a Python $min or later before following the setup in CLAUDE.md, or ask Kelly."
    else
        msg="No .venv in this checkout yet. Before the first build, set it up as CLAUDE.md, Build and test describes; python3 on PATH is suitable: $(describe "$py")."
    fi
fi

[ -n "$msg" ] || exit 0

jq -n --arg m "$msg" '{
    systemMessage: ("Loris Python check: " + $m),
    hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $m}
}'
