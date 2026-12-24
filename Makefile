# Makefile for everything outside aws-multi/ (aws-multi has its own Makefile):
# the Python environment for the scripts and the repository-wide lint.
#
# Quick start:
#   make setup-init   # First-time setup
#   make lint         # yamllint and cfn-lint, same as the Lint workflow
#
# For all targets: make help

.PHONY: help update-uv setup-venv setup-init install-python-deps install-ci \
        lock-python update-python-deps lint-yaml lint-cfn lint clean clean-all

################################################################################
# Variables
TOOL_VERSIONS := .tool-versions
export UV_PROJECT_ENVIRONMENT := .venv
export UV_PYTHON := $(shell awk '$$1 == "python" {print $$2}' $(TOOL_VERSIONS) 2>/dev/null)
ifeq ($(strip $(UV_PYTHON)),)
$(error No python version found in $(TOOL_VERSIONS))
endif

VENV_DIR := .venv

.DEFAULT_GOAL := help

################################################################################
# Help
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ''
	@echo 'aws-multi has its own Makefile: make -C aws-multi help'

################################################################################
# Setup
update-uv: ## Update uv, check it against pyproject.toml and pin it in .tool-versions
	@$(MAKE) -C aws-multi update-uv

setup-venv: ## Create .venv using uv (version from .tool-versions)
	@[ -d $(VENV_DIR) ] || uv venv $(VENV_DIR) --python $(UV_PYTHON) --seed
	@[ -f $(VENV_DIR)/bin/python ] || (echo "Error: venv not created"; exit 1)
	@echo "Python: $$($(VENV_DIR)/bin/python --version)"

setup-init: setup-venv lock-python install-python-deps ## First-time setup (venv, lock, install all)

################################################################################
# Installation
install-python-deps: setup-venv ## Install the script dependencies and the lint tools
	uv sync --all-groups

install-ci: install-python-deps ## Install all dependencies for CI

################################################################################
# Dependency management
lock-python: setup-venv ## Regenerate uv.lock from pyproject.toml
	uv lock

update-python-deps: setup-venv ## Update dependencies to latest compatible versions
	uv lock --upgrade

################################################################################
# Linting
lint-yaml: install-python-deps ## Lint .github/ with yamllint
	uv run yamllint -c .github/linters/.yaml-lint.yml -f parsable .github/

lint-cfn: install-python-deps ## Lint CloudFormation templates (*/cfn/*.yaml) with cfn-lint
	uv run cfn-lint --config-file .github/linters/.cfnlintrc

lint: lint-yaml lint-cfn ## Run all linters

################################################################################
# Cleanup
clean: ## Remove caches and compiled files
	find . -path ./aws-multi -prune -o -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -path ./aws-multi -prune -o -type f -name "*.py[co]" -delete 2>/dev/null || true

clean-all: clean ## Remove everything including .venv
	rm -rf $(VENV_DIR)
