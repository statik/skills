# Justfile for skills repository
# https://github.com/casey/just

# Model aliases for convenience
anthropic_sonnet := "anthropic/claude-sonnet-4-5-20250929"
bedrock_sonnet := "bedrock/us.anthropic.claude-sonnet-4-5-20250929-v1:0"
openai_o3 := "openai/o3"

# Default recipe - show available commands
default:
    @just --list

# Setup development environment
setup:
    cd evals && uv sync

# Validate all skills using agentskills (from skills-ref package)
validate:
    uvx --from skills-ref agentskills validate skills/dns-troubleshooter
    uvx --from skills-ref agentskills validate skills/design-memo

# Run evals using Claude Code CLI with Anthropic API for scoring
test-claude-anthropic log_dir="" display="":
    cd evals && uv run inspect eval dns_skill_eval.py --model {{ anthropic_sonnet }} {{ if log_dir != "" { "--log-dir " + log_dir } else { "" } }} {{ if display != "" { "--display " + display } else { "" } }}

# Run evals using Claude Code CLI with AWS Bedrock for scoring
test-claude-bedrock log_dir="" display="":
    cd evals && uv run inspect eval dns_skill_eval.py --model {{ bedrock_sonnet }} {{ if log_dir != "" { "--log-dir " + log_dir } else { "" } }} {{ if display != "" { "--display " + display } else { "" } }}

# Run evals using Codex CLI with OpenAI scoring
test-codex log_dir="" display="":
    cd evals && DNS_SKILL_RUNNER=codex uv run inspect eval dns_skill_eval.py --model {{ openai_o3 }} {{ if log_dir != "" { "--log-dir " + log_dir } else { "" } }} {{ if display != "" { "--display " + display } else { "" } }}

# Alias: default test command (Claude Code CLI + Anthropic)
test log_dir="" display="": (test-claude-anthropic log_dir display)

# Run tier-1 design-memo HTML scorer tests (no LLM calls, fast)
test-design-memo:
    cd evals && uv run pytest test_html_scorers.py -v

# Start the test DNS server (runs in foreground)
dns-server:
    cd evals && uv run python dns_server.py

# Run quick validation: structure checks plus tier-1 design-memo scorer tests
check: validate test-design-memo
    @echo "All validation checks passed!"

# Tier-2: end-to-end design-memo eval via Claude Code CLI (LOCAL ONLY — costs LLM calls; not run in CI)
test-design-memo-cli log_dir="" display="":
    cd evals && uv run inspect eval design_memo_eval.py --model {{ anthropic_sonnet }} {{ if log_dir != "" { "--log-dir " + log_dir } else { "" } }} {{ if display != "" { "--display " + display } else { "" } }}

# Clean generated files
clean:
    rm -rf evals/.venv
    rm -rf evals/__pycache__
    find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
    find . -type f -name "*.pyc" -delete 2>/dev/null || true

# Create a new release
# Usage: just release 1.0.0
# Tag drives the release; release.yml verifies every skill's metadata.version matches.
release version:
    #!/usr/bin/env bash
    set -euo pipefail

    # Verify every skill's SKILL.md metadata.version matches the requested tag
    mismatch=0
    for skill_dir in skills/*/; do
        skill_name=$(basename "$skill_dir")
        skill_version=$(grep -A1 '^metadata:' "$skill_dir/SKILL.md" | grep 'version:' | sed 's/.*version: //')
        if [ "$skill_version" != "{{ version }}" ]; then
            echo "Error: $skill_name version mismatch (SKILL.md: $skill_version, tag: {{ version }})"
            mismatch=1
        fi
    done
    if [ "$mismatch" = "1" ]; then
        echo ""
        echo "Bump each skill's metadata.version to {{ version }} before tagging."
        exit 1
    fi

    # Check for uncommitted changes
    if ! git diff --quiet HEAD; then
        echo "Error: You have uncommitted changes. Please commit first."
        exit 1
    fi

    # Create and push tag
    echo "Creating tag v{{ version }}..."
    git tag -a "v{{ version }}" -m "Release v{{ version }}"
    git push origin "v{{ version }}"
    echo ""
    echo "Tag v{{ version }} pushed. GitHub Actions will create the release."
    echo "Watch progress at: https://github.com/$(git remote get-url origin | sed 's/.*github.com[:/]//' | sed 's/.git$//')/actions"

# Install one or all skills to Claude Code (skill="" or skill="all" → all skills)
install-claude skill="all":
    ./install.sh --claude {{ if skill == "all" { "--all-skills" } else { skill } }}

# Install one or all skills to Codex CLI
install-codex skill="all":
    ./install.sh --codex {{ if skill == "all" { "--all-skills" } else { skill } }}

# Install one or all skills to OpenCode
install-opencode skill="all":
    ./install.sh --opencode {{ if skill == "all" { "--all-skills" } else { skill } }}

# Install one or all skills to Claude Desktop
install-desktop skill="all":
    ./install.sh --desktop {{ if skill == "all" { "--all-skills" } else { skill } }}

# Install one or all skills to GitHub Copilot in a project
install-copilot skill="all" project=".":
    ./install.sh --copilot {{ if skill == "all" { "--all-skills" } else { skill } }} {{project}}

# Install one or all skills to every global location
install-all skill="all":
    ./install.sh --all {{ if skill == "all" { "--all-skills" } else { skill } }}
