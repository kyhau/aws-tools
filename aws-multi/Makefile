# Makefile for aws-multi (awslib and scripts) using uv
#
# Quick start:
#   make setup-init              # First-time setup
#   make test-with-coverage      # Run tests
#   make pre-commit              # Format, lint, test (run before committing)
#
# For all targets: make help

.PHONY: help update-uv setup-venv setup-init install-python-deps install-ci \
        lock-python update-python-deps \
        test test-with-coverage \
        format-python lint-python lint-scripts lint pre-commit \
        build clean clean-all

################################################################################
# Variables
export UV_PROJECT_ENVIRONMENT := .venv
TOOL_VERSIONS := ../.tool-versions
export UV_PYTHON := $(shell awk '$$1 == "python" {print $$2}' $(TOOL_VERSIONS) 2>/dev/null)
ifeq ($(strip $(UV_PYTHON)),)
$(error No python version found in $(TOOL_VERSIONS))
endif

SRC_PATHS  := awslib
TEST_PATHS := tests
VENV_DIR   := .venv

.DEFAULT_GOAL := help

################################################################################
# Help
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ''
	@echo 'Quick start:'
	@echo '  make setup-init && make test-with-coverage'

################################################################################
# Setup
update-uv: ## Update uv, check it against pyproject.toml and pin it in the root .tool-versions
	@if uv self update --dry-run >/dev/null 2>&1; then \
		uv self update; \
	elif command -v brew >/dev/null 2>&1 && brew list --formula uv >/dev/null 2>&1; then \
		brew upgrade uv; \
	else \
		echo "INFO: uv was not installed by its standalone installer or Homebrew; update it with your package manager"; \
	fi
	@uv version --no-sync --short >/dev/null || \
		(echo "ERROR: $$(uv --version) is outside [tool.uv] required-version in pyproject.toml"; exit 1)
	@version=$$(uv --version) && version=$${version#uv } && version=$${version%% *} && \
	python3 -c 'import pathlib, re, sys; p = pathlib.Path(sys.argv[2]); text, count = re.subn(r"(?m)^uv .+$$", "uv " + sys.argv[1], p.read_text()); count == 1 or sys.exit("Expected one uv entry in " + sys.argv[2]); p.write_text(text)' "$$version" "$(TOOL_VERSIONS)" && \
	echo "Pinned uv $$version in $(TOOL_VERSIONS)"

setup-venv: ## Create .venv using uv (version from the root .tool-versions)
	@[ -d $(VENV_DIR) ] || uv venv $(VENV_DIR) --python $(UV_PYTHON) --seed
	@[ -f $(VENV_DIR)/bin/python ] || (echo "Error: venv not created"; exit 1)
	@echo "Python: $$($(VENV_DIR)/bin/python --version)"

setup-init: setup-venv lock-python install-python-deps ## First-time setup (venv, lock, install all)

################################################################################
# Installation
install-python-deps: setup-venv ## Install all Python dependency groups (main + dev + test)
	uv sync --all-groups

install-ci: install-python-deps ## Install all dependencies for CI

################################################################################
# Dependency management
lock-python: setup-venv ## Regenerate uv.lock from pyproject.toml
	uv lock

update-python-deps: setup-venv ## Update Python dependencies to latest compatible versions
	uv lock --upgrade

################################################################################
# Testing
test: install-python-deps ## Run all tests
	uv run pytest $(TEST_PATHS)

test-with-coverage: install-python-deps ## Run all tests with branch coverage and an 80% gate
	uv run pytest $(TEST_PATHS) \
		-v \
		$(foreach p,$(SRC_PATHS),--cov=$(p)) \
		--cov-branch \
		--cov-fail-under=80 \
		--cov-report=term-missing \
		--cov-report=xml:coverage.xml

################################################################################
# Code quality
format-python: install-python-deps ## Format Python code with black
	uv run black $(SRC_PATHS) $(TEST_PATHS)

lint-python: install-python-deps ## Lint Python code with flake8
	uv run flake8 $(SRC_PATHS) $(TEST_PATHS)

lint-scripts: install-python-deps ## Check scripts/ for syntax errors, undefined names and unused imports
	uv run flake8 --select=E9,F63,F7,F82,F401 scripts

lint: lint-python lint-scripts ## Run all linters

pre-commit: format-python lint test-with-coverage ## Format, lint, test (run before committing)

################################################################################
# Build
build: setup-venv ## Build the Python package
	uv build

################################################################################
# Cleanup
clean: ## Remove test and build artifacts
	rm -rf build dist coverage.xml htmlcov
	find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name ".pytest_cache" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.egg-info" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name ".coverage" -type f -delete 2>/dev/null || true
	find . -name "*.pyc" -type f -delete 2>/dev/null || true

clean-all: clean ## Remove everything including .venv
	rm -rf $(VENV_DIR)
