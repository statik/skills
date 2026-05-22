#!/usr/bin/env bash
set -euo pipefail

# Skills installer - installs skills to various AI assistant platforms
# Usage: ./install.sh [--claude|--codex|--opencode|--copilot|--desktop|--all] [skill-name|--all-skills] [project-path]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_ROOT="$SCRIPT_DIR/skills"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

list_all_skills() {
    find "$SKILLS_ROOT" -mindepth 1 -maxdepth 1 -type d -exec basename {} \;
}

resolve_skill_path() {
    local name="$1"
    local path="$SKILLS_ROOT/$name"
    [[ -d "$path" ]] || error "Skill not found: $path"
    echo "$path"
}

install_to_dir() {
    local skill_name="$1"
    local dest_dir="$2"
    local platform_label="$3"
    local skill_path
    skill_path="$(resolve_skill_path "$skill_name")"
    info "Installing $skill_name to $platform_label: $dest_dir/$skill_name"
    mkdir -p "$dest_dir"
    cp -r "$skill_path" "$dest_dir/"
}

install_claude_code() {
    install_to_dir "$1" "$HOME/.claude/skills" "Claude Code"
}

install_opencode() {
    install_to_dir "$1" "$HOME/.config/opencode/skills" "OpenCode"
}

install_codex() {
    install_to_dir "$1" "${CODEX_HOME:-$HOME/.codex}/skills" "Codex CLI"
}

install_copilot() {
    local skill_name="$1"
    local project_root="${2:-.}"
    install_to_dir "$skill_name" "$project_root/.github/skills" "GitHub Copilot"
}

install_claude_desktop() {
    local skill_name="$1"
    local dest_dir
    case "$(uname -s)" in
    Darwin) dest_dir="$HOME/Library/Application Support/Claude/skills" ;;
    Linux) dest_dir="$HOME/.config/claude/skills" ;;
    MINGW* | MSYS* | CYGWIN*) dest_dir="${APPDATA}/Claude/skills" ;;
    *) error "Unsupported platform for Claude Desktop" ;;
    esac
    install_to_dir "$skill_name" "$dest_dir" "Claude Desktop"
}

# Iterate a platform installer over a list of skills (newline-separated)
install_all_skills_for() {
    local installer="$1"
    shift
    local skills="$1"
    local skill
    while IFS= read -r skill; do
        [[ -n "$skill" ]] || continue
        "$installer" "$skill"
    done <<<"$skills"
}

resolve_skill_list() {
    local arg="${1:-}"
    if [[ -z "$arg" || "$arg" == "--all-skills" ]]; then
        list_all_skills
    else
        echo "$arg"
    fi
}

install_all_platforms() {
    local skills="$1"
    info "Installing to all global platforms..."
    install_all_skills_for install_claude_code "$skills"
    install_all_skills_for install_codex "$skills"
    install_all_skills_for install_opencode "$skills"
    install_all_skills_for install_claude_desktop "$skills"
    warn "Copilot requires a project directory. Use --copilot [skill] <project-path>."
}

show_help() {
    cat <<EOF
Skills Installer

Usage: ./install.sh <platform> [skill-name|--all-skills] [project-path]

Platforms:
  --claude       Install to Claude Code (~/.claude/skills/)
  --codex        Install to Codex CLI (~/.codex/skills/)
  --opencode     Install to OpenCode (~/.config/opencode/skills/)
  --copilot      Install to GitHub Copilot (.github/skills/ in project)
  --desktop      Install to Claude Desktop (platform-specific)
  --all          Install to all global locations (Codex, Claude Code, OpenCode, Desktop)
  --help         Show this help message

Arguments:
  skill-name     Name of a skill in skills/ (e.g. design-memo, dns-troubleshooter).
                 Omit or pass --all-skills to install every skill in skills/.
  project-path   Project path for Copilot install (default: current directory).

Available skills:
$(list_all_skills | sed 's/^/  /')

Examples:
  ./install.sh --claude                          # install all skills to Claude Code
  ./install.sh --claude design-memo              # install one skill to Claude Code
  ./install.sh --all                             # install every skill to every global platform
  ./install.sh --copilot dns-troubleshooter ./   # install one skill to Copilot in current project
  ./install.sh --copilot --all-skills ./         # install every skill to Copilot in current project
EOF
}

case "${1:-}" in
--claude)
    install_all_skills_for install_claude_code "$(resolve_skill_list "${2:-}")"
    ;;
--codex)
    install_all_skills_for install_codex "$(resolve_skill_list "${2:-}")"
    ;;
--opencode)
    install_all_skills_for install_opencode "$(resolve_skill_list "${2:-}")"
    ;;
--copilot)
    skills="$(resolve_skill_list "${2:-}")"
    project="${3:-.}"
    while IFS= read -r skill; do
        [[ -n "$skill" ]] || continue
        install_copilot "$skill" "$project"
    done <<<"$skills"
    ;;
--desktop)
    install_all_skills_for install_claude_desktop "$(resolve_skill_list "${2:-}")"
    ;;
--all)
    install_all_platforms "$(resolve_skill_list "${2:-}")"
    ;;
--help | -h | "")
    show_help
    ;;
*)
    error "Unknown option: $1. Use --help for usage."
    ;;
esac
