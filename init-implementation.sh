#!/usr/bin/env bash
#
# Initialize the implementation phase (Gates 8-12) for a BASIL project
#
# Usage: ./init-implementation.sh <target-directory> <basil-project-path> [project-name]
#
# Example:
#   ./init-implementation.sh ./my-project ../my-project "My Project"
#
# Note: The target directory and basil project path can be the same directory
# if you ran init-requirements.sh there and completed Gates 0-7 in place.
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHASE_DIR="$SCRIPT_DIR/implementation"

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
Usage: $(basename "$0") <target-directory> <basil-project-path> [project-name]

Initialize the implementation phase (Phase 2: Gates 8-12) for a project that
has completed requirements engineering (Phase 1: Gates 0-7).

Arguments:
    target-directory    Directory where the implementation project will be created
    basil-project-path  Path to the completed requirements project
    project-name        (Optional) Name of the project

Example:
    $(basename "$0") ./my-impl ../basil-output "My Project"
    $(basename "$0") ./my-project ./my-project "My Project"  # same dir

EOF
    exit 1
}

# Validate arguments
if [[ $# -lt 2 ]]; then
    usage
fi

TARGET_DIR="$1"
BASIL_PATH="$2"
PROJECT_NAME="${3:-$(basename "$TARGET_DIR")}"

# Validate BASIL project
if [[ ! -f "$BASIL_PATH/project-state.yaml" ]]; then
    print_error "Requirements project not found at $BASIL_PATH"
    echo "Expected to find project-state.yaml in the requirements project directory"
    exit 1
fi

# Check BASIL gate status
BASIL_GATE=$(grep "current_gate:" "$BASIL_PATH/project-state.yaml" | head -1 | awk '{print $2}')
if [[ -z "$BASIL_GATE" ]] || [[ "$BASIL_GATE" -lt 7 ]]; then
    print_warn "Requirements project may not be at Gate 7 yet (current gate: $BASIL_GATE)"
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

print_info "Initializing implementation phase"
print_info "  Target:              $TARGET_DIR"
print_info "  Requirements project: $BASIL_PATH"
print_info "  Project:             $PROJECT_NAME"
echo ""

# Create target directory
mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
BASIL_ABS_PATH="$(cd "$BASIL_PATH" && pwd)"

# Determine if target and basil are the same directory
SAME_DIR=false
TARGET_REAL="$(readlink -f "$TARGET_DIR")"
BASIL_REAL="$(readlink -f "$BASIL_ABS_PATH")"
if [[ "$TARGET_REAL" == "$BASIL_REAL" ]]; then
    SAME_DIR=true
    print_info "Target and requirements project are the same directory"
fi

# Create directory structure
print_info "Creating directory structure..."

mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/src/services"
mkdir -p "$TARGET_DIR/src/shared"
mkdir -p "$TARGET_DIR/src/migrations"
mkdir -p "$TARGET_DIR/docs/gate-8-dev-readiness/slice-plans"
mkdir -p "$TARGET_DIR/docs/gate-9-slices"
mkdir -p "$TARGET_DIR/docs/gate-10-integration"
mkdir -p "$TARGET_DIR/docs/gate-11-release/runbooks"
mkdir -p "$TARGET_DIR/docs/gate-12-post-release"
mkdir -p "$TARGET_DIR/traceability"
mkdir -p "$TARGET_DIR/contracts/openapi"
mkdir -p "$TARGET_DIR/contracts/asyncapi"
mkdir -p "$TARGET_DIR/contracts/schemas/common"
mkdir -p "$TARGET_DIR/contracts/schemas/domain"
mkdir -p "$TARGET_DIR/contracts/versions"
mkdir -p "$TARGET_DIR/infrastructure/monitoring"
mkdir -p "$TARGET_DIR/tests/smoke"
mkdir -p "$TARGET_DIR/tests/performance"
mkdir -p "$TARGET_DIR/tests/regression"
mkdir -p "$TARGET_DIR/schemas"

print_success "Directory structure created"

# Link BASIL project artifacts so implementation agents can find them at basil/ paths
print_info "Linking requirements project..."
mkdir -p "$TARGET_DIR/basil"
if [[ "$SAME_DIR" == true ]]; then
    # Same directory: create symlinks to sibling dirs
    ln -sfn "$TARGET_DIR/docs" "$TARGET_DIR/basil/docs"
    ln -sfn "$TARGET_DIR/traceability" "$TARGET_DIR/basil/traceability"
    ln -sfn "$TARGET_DIR/schemas" "$TARGET_DIR/basil/schemas"
    cp "$TARGET_DIR/project-state.yaml" "$TARGET_DIR/basil/basil-project-state.yaml"
else
    # Separate directories: symlink to source
    ln -sfn "$BASIL_ABS_PATH/docs" "$TARGET_DIR/basil/docs"
    ln -sfn "$BASIL_ABS_PATH/traceability" "$TARGET_DIR/basil/traceability"
    ln -sfn "$BASIL_ABS_PATH/schemas" "$TARGET_DIR/basil/schemas"
    if [[ -f "$BASIL_ABS_PATH/project-state.yaml" ]]; then
        cp "$BASIL_ABS_PATH/project-state.yaml" "$TARGET_DIR/basil/basil-project-state.yaml"
    fi
fi
print_success "Requirements project linked at basil/"

# Copy implementation agent definitions (replace requirements agents)
print_info "Installing implementation agents..."
for agent_file in "$PHASE_DIR/agents"/*.md; do
    if [[ -f "$agent_file" ]]; then
        cp "$agent_file" "$TARGET_DIR/.claude/agents/"
        print_success "  $(basename "$agent_file")"
    fi
done

# Remove requirements-only agents that aren't in the implementation set
for existing_agent in "$TARGET_DIR/.claude/agents"/*.md; do
    agent_name="$(basename "$existing_agent")"
    if [[ ! -f "$PHASE_DIR/agents/$agent_name" ]]; then
        # Check if it's a requirements agent we should remove
        case "$agent_name" in
            ELICITOR.md|ANALYST.md|SPEC-WRITER.md|VALIDATOR.md|MODELER.md|ARCHITECT.md|TEST-STRATEGIST.md)
                rm "$existing_agent"
                print_info "  Removed requirements agent: $agent_name"
                ;;
        esac
    fi
done

# Copy implementation schemas
print_info "Copying implementation schemas..."
if [[ -f "$PHASE_DIR/schemas/artifacts.yaml" ]]; then
    cp "$PHASE_DIR/schemas/artifacts.yaml" "$TARGET_DIR/schemas/implementation-artifacts.yaml"
    print_success "  implementation-artifacts.yaml"
fi

# Create implementation project-state.yaml
DATE=$(date +%Y-%m-%d)
print_info "Creating implementation project-state.yaml..."

# Save requirements state if it exists
if [[ -f "$TARGET_DIR/project-state.yaml" ]]; then
    cp "$TARGET_DIR/project-state.yaml" "$TARGET_DIR/requirements-project-state.yaml"
    print_info "  Backed up requirements state to requirements-project-state.yaml"
fi

sed -e "s|^  project_name: \"\"|  project_name: \"$PROJECT_NAME\"|" \
    -e "s|^  basil_project_path: \"\"|  basil_project_path: \"$BASIL_ABS_PATH\"|" \
    -e "s|^  created_date: \"\"|  created_date: \"$DATE\"|" \
    -e "s|^  last_updated: \"\"|  last_updated: \"$DATE\"|" \
    "$PHASE_DIR/project-state.template.yaml" > "$TARGET_DIR/project-state.yaml"
print_success "Implementation project-state.yaml created"

# Create .claude/settings.local.json
print_info "Creating Claude settings..."
cat > "$TARGET_DIR/.claude/settings.local.json" << 'EOF'
{
  "permissions": {
    "allow": [
      "Bash(git *)",
      "Bash(docker *)",
      "Bash(docker-compose *)",
      "Bash(pytest *)",
      "Bash(python *)",
      "Bash(pip *)",
      "Bash(npm *)",
      "Bash(node *)",
      "Bash(make *)",
      "Bash(ls *)",
      "Bash(cat *)",
      "Bash(grep *)",
      "Bash(find *)",
      "Read",
      "Write",
      "Edit"
    ],
    "deny": []
  }
}
EOF
print_success "Claude settings created"

# Create initial traceability files
print_info "Creating traceability files..."

# Copy RTM from requirements project and extend it
if [[ -f "$BASIL_ABS_PATH/traceability/rtm.yaml" ]]; then
    cp "$BASIL_ABS_PATH/traceability/rtm.yaml" "$TARGET_DIR/traceability/rtm.yaml"
    echo "" >> "$TARGET_DIR/traceability/rtm.yaml"
    echo "# BASIL Implementation Extensions" >> "$TARGET_DIR/traceability/rtm.yaml"
    echo "# Added by init-implementation.sh on $DATE" >> "$TARGET_DIR/traceability/rtm.yaml"
    print_success "  RTM extended from requirements"
fi

# Create slice mapping file
cat > "$TARGET_DIR/traceability/slice-mapping.yaml" << EOF
# Slice to Requirement Mapping
# Populated by orchestrator during Gate 8

metadata:
  project_name: "$PROJECT_NAME"
  created_date: "$DATE"
  last_updated: "$DATE"

slices: []
EOF
print_success "  slice-mapping.yaml"

# Create coverage report template
cat > "$TARGET_DIR/traceability/coverage-report.md" << EOF
# Traceability Coverage Report

**Project:** $PROJECT_NAME
**Date:** $DATE
**Status:** Not Started

## Requirements Coverage

| Priority | Total | Implemented | Tested | Coverage |
|----------|-------|-------------|--------|----------|
| Must Have | - | - | - | - |
| Should Have | - | - | - | - |
| Could Have | - | - | - | - |
| **Total** | **-** | **-** | **-** | **-** |

*This report will be updated by the traceability agent.*
EOF
print_success "  coverage-report.md"

# Create contracts README
cat > "$TARGET_DIR/contracts/README.md" << EOF
# API Contracts

This directory contains API contracts baselined from Gate 6 design.

## Structure

- \`openapi/\` - OpenAPI 3.1.0 specifications for REST APIs
- \`asyncapi/\` - AsyncAPI specifications for event-driven interfaces
- \`schemas/\` - Shared schema definitions
  - \`common/\` - Common schemas (errors, pagination, etc.)
  - \`domain/\` - Domain model schemas
- \`versions/\` - Version changelog

## Contract Management

Contracts are managed by the contract-schema agent.

- No breaking changes without versioning plan
- All changes require contract tests
- See CHANGELOG.md for version history
EOF
print_success "  contracts/README.md"

# Create infrastructure files
cat > "$TARGET_DIR/infrastructure/docker-compose.yaml" << EOF
# Docker Compose - Production
# Generated by init-implementation.sh

version: '3.8'

services:
  # Services will be added as slices are implemented
  # See docs/gate-8-dev-readiness/dev-environment.md

networks:
  default:
    name: ${PROJECT_NAME,,// /-}-network

volumes:
  postgres_data:
  minio_data:
EOF
print_success "  infrastructure/docker-compose.yaml"

# Update .gitignore for implementation
if [[ -f "$TARGET_DIR/.gitignore" ]]; then
    # Append implementation-specific ignores if not already present
    if ! grep -q "# Implementation" "$TARGET_DIR/.gitignore" 2>/dev/null; then
        cat >> "$TARGET_DIR/.gitignore" << 'EOF'

# Implementation
__pycache__/
*.py[cod]
*$py.class
venv/
.venv/
*.egg-info/
node_modules/
.env
.env.local
secrets/
*.pem
*.key
logs/
*.log
.coverage
htmlcov/
.pytest_cache/
EOF
        print_success "  .gitignore updated"
    fi
else
    cat > "$TARGET_DIR/.gitignore" << 'EOF'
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

# Implementation
__pycache__/
*.py[cod]
*$py.class
venv/
.venv/
*.egg-info/
node_modules/
.env
.env.local
secrets/
*.pem
*.key
logs/
*.log
.coverage
htmlcov/
.pytest_cache/
EOF
    print_success "  .gitignore created"
fi

# Final summary
echo ""
print_success "Implementation phase initialized successfully!"
echo ""
echo -e "${BLUE}Project structure:${NC}"
echo "  src/             - Implementation source code"
echo "  docs/            - Gate documentation (gates 8-12)"
echo "  traceability/    - RTM and coverage reports"
echo "  contracts/       - API contracts"
echo "  infrastructure/  - Deployment configuration"
echo "  tests/           - Test suites"
echo "  basil/           - Symlinks to requirements artifacts"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. cd $TARGET_DIR"
echo "  2. Start Claude Code: claude"
echo "  3. Begin implementation: 'Start implementing the requirements'"
echo ""
echo "The orchestrator will:"
echo "  - Load the requirements from the completed project"
echo "  - Create slice plans"
echo "  - Guide you through Gates 8-12"
echo ""
