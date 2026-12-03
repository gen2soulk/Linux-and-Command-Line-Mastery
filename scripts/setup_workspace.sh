#!/usr/bin/env bash
#
# setup_workspace.sh — create a standard project directory layout and log every action.
#
# Demonstrates: variables, arguments, conditionals, loops, functions,
# redirection (>> and 2>), exit codes and a safe "strict mode".
#
# Usage:
#   ./setup_workspace.sh <project-name> [base-dir]
#   ./setup_workspace.sh --help
#
# Example:
#   ./setup_workspace.sh webapp /tmp/projects
#
set -euo pipefail   # stop on errors, unset variables and failed pipes

# ---------- Variables -------------------------------------------------------
SCRIPT_NAME="$(basename "$0")"
PROJECT_NAME="${1:-}"                 # first argument (empty if missing)
BASE_DIR="${2:-$HOME/projects}"       # second argument, default ~/projects
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"
SUBDIRS=(src docs tests logs config backups)   # an array of folders to create
CREATED=0
SKIPPED=0

# ---------- Functions -------------------------------------------------------
usage() {
    echo "Usage: $SCRIPT_NAME <project-name> [base-dir]"
    echo "Creates <base-dir>/<project-name>/{${SUBDIRS[*]// /,}} and a log file."
}

log() {
    # Write a timestamped line to the screen AND append it to the log file.
    local level="$1"; shift
    local line="[$(date '+%H:%M:%S')] [$level] $*"
    echo "$line"
    # Only append once the logs folder exists.
    if [[ -d "$PROJECT_DIR/logs" ]]; then
        echo "$line" >> "$LOG_FILE"
    fi
}

# ---------- Argument checks (conditionals) ----------------------------------
if [[ "$PROJECT_NAME" == "-h" || "$PROJECT_NAME" == "--help" ]]; then
    usage
    exit 0
fi

if [[ -z "$PROJECT_NAME" ]]; then
    echo "Error: no project name given." >&2      # errors go to stderr
    usage >&2
    exit 1
fi

# Allow only letters, digits, dash and underscore in the name.
if [[ ! "$PROJECT_NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "Error: '$PROJECT_NAME' contains invalid characters." >&2
    exit 2
fi

PROJECT_DIR="$BASE_DIR/$PROJECT_NAME"
LOG_FILE="$PROJECT_DIR/logs/setup.log"

# ---------- Main work (loop) -----------------------------------------------
mkdir -p "$PROJECT_DIR/logs"
echo "=== Setup run started $TIMESTAMP by $(whoami) ===" >> "$LOG_FILE"
log INFO "Project directory: $PROJECT_DIR"

for dir in "${SUBDIRS[@]}"; do
    target="$PROJECT_DIR/$dir"
    # A .gitkeep marker means this script already set the folder up on an earlier run.
    if [[ -f "$target/.gitkeep" ]]; then
        log SKIP "$dir/ already exists"
        SKIPPED=$((SKIPPED + 1))
    else
        mkdir -p "$target"
        touch "$target/.gitkeep"           # keeps empty folders in git
        log OK "created $dir/"
        CREATED=$((CREATED + 1))
    fi
done

# Create a README only if one does not exist yet.
if [[ ! -f "$PROJECT_DIR/README.md" ]]; then
    printf "# %s\n\nCreated by %s on %s\n" "$PROJECT_NAME" "$SCRIPT_NAME" "$TIMESTAMP" \
        > "$PROJECT_DIR/README.md"
    log OK "created README.md"
fi

# Lock down the config folder: owner full access, group read/execute, others nothing.
chmod 750 "$PROJECT_DIR/config"
log OK "set permissions 750 on config/"

log INFO "Done: $CREATED created, $SKIPPED skipped. Log: $LOG_FILE"
exit 0
