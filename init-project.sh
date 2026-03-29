#!/usr/bin/env bash
#
# Initialize a new project with the requirements engineering agent team
#
# Usage: ./init-project.sh /path/to/new/project [project-name]
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[OK]${NC} $1"; }
print_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

usage() {
    cat <<EOF
Usage: $(basename "$0") <target-directory> [project-name]

Initialize a new project with the requirements engineering agent team.

Arguments:
    target-directory    Path to the new project directory (will be created if needed)
    project-name        Optional project name (defaults to directory name)

Example:
    $(basename "$0") ~/projects/customer-portal "Customer Portal"
    $(basename "$0") ./my-new-project

EOF
    exit 1
}

# Check arguments
if [[ $# -lt 1 ]]; then
    usage
fi

TARGET_DIR="$1"
PROJECT_NAME="${2:-$(basename "$TARGET_DIR")}"
TODAY=$(date +%Y-%m-%d)

print_info "Initializing requirements engineering project"
print_info "  Blueprint: $SCRIPT_DIR"
print_info "  Target:    $TARGET_DIR"
print_info "  Project:   $PROJECT_NAME"
echo ""

# Create target directory if needed
if [[ ! -d "$TARGET_DIR" ]]; then
    print_info "Creating target directory..."
    mkdir -p "$TARGET_DIR"
    print_success "Created $TARGET_DIR"
else
    print_warn "Target directory already exists"
fi

# Check for existing .claude/agents to avoid overwriting
if [[ -d "$TARGET_DIR/.claude/agents" ]]; then
    print_warn "Existing .claude/agents/ found"
    read -p "Overwrite agent definitions? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Skipping agent installation"
        SKIP_AGENTS=true
    else
        SKIP_AGENTS=false
    fi
else
    SKIP_AGENTS=false
fi

# Create directory structure
print_info "Creating directory structure..."

mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/docs/gate-0-intake"
mkdir -p "$TARGET_DIR/docs/gate-1-discovery"
mkdir -p "$TARGET_DIR/docs/gate-2-requirements"
mkdir -p "$TARGET_DIR/docs/gate-3-baseline/use-cases"
mkdir -p "$TARGET_DIR/docs/gate-4-models/sequences"
mkdir -p "$TARGET_DIR/docs/gate-4-models/state-machines"
mkdir -p "$TARGET_DIR/docs/gate-5-architecture/adrs"
mkdir -p "$TARGET_DIR/docs/gate-6-design/interfaces"
mkdir -p "$TARGET_DIR/docs/gate-7-test/acceptance-tests"
mkdir -p "$TARGET_DIR/traceability"
mkdir -p "$TARGET_DIR/schemas"

print_success "Directory structure created"

# Copy agent definitions
if [[ "$SKIP_AGENTS" != true ]]; then
    print_info "Copying agent definitions..."

    for agent_file in "$SCRIPT_DIR/agents"/*.md; do
        if [[ -f "$agent_file" ]]; then
            cp "$agent_file" "$TARGET_DIR/.claude/agents/"
            print_success "  $(basename "$agent_file")"
        fi
    done
fi

# Copy schemas
print_info "Copying schemas..."
if [[ -f "$SCRIPT_DIR/schemas/artifacts.yaml" ]]; then
    cp "$SCRIPT_DIR/schemas/artifacts.yaml" "$TARGET_DIR/schemas/"
    print_success "  artifacts.yaml"
fi

# Create project-state.yaml from template
print_info "Creating project-state.yaml..."
if [[ -f "$TARGET_DIR/project-state.yaml" ]]; then
    print_warn "project-state.yaml already exists, skipping"
else
    if [[ -f "$SCRIPT_DIR/project-state.template.yaml" ]]; then
        # Copy and customize the template
        sed -e "s/^project_name: \"\"/project_name: \"$PROJECT_NAME\"/" \
            -e "s/^created_date: \"\"/created_date: \"$TODAY\"/" \
            -e "s/^last_updated: \"\"/last_updated: \"$TODAY\"/" \
            "$SCRIPT_DIR/project-state.template.yaml" > "$TARGET_DIR/project-state.yaml"
        print_success "project-state.yaml created"
    else
        print_error "Template not found: $SCRIPT_DIR/project-state.template.yaml"
    fi
fi

# Copy README as PROCESS.md (to not conflict with project's own README)
print_info "Copying process documentation..."
if [[ -f "$SCRIPT_DIR/README.md" ]]; then
    cp "$SCRIPT_DIR/README.md" "$TARGET_DIR/PROCESS.md"
    print_success "  PROCESS.md (requirements engineering guide)"
fi

# Create a minimal .gitignore if none exists
if [[ ! -f "$TARGET_DIR/.gitignore" ]]; then
    print_info "Creating .gitignore..."
    cat > "$TARGET_DIR/.gitignore" <<'GITIGNORE'
# Editor
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Claude Code
.claude/settings.local.json
GITIGNORE
    print_success ".gitignore created"
fi

echo ""
print_success "Project initialized successfully!"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. Navigate to the project:"
echo "     cd $TARGET_DIR"
echo ""
echo "  2. Start Claude Code:"
echo "     claude"
echo ""
echo "  3. Begin the requirements process:"
echo "     > Start the requirements engineering process for $PROJECT_NAME"
echo ""
echo -e "${BLUE}Directory structure:${NC}"
echo ""
tree -L 2 "$TARGET_DIR" 2>/dev/null || find "$TARGET_DIR" -maxdepth 2 -type d | head -20
echo ""
