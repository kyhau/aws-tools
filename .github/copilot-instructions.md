# Copilot instructions

Repo layout, make targets, CI and skill triggers are in [AGENTS.md](../AGENTS.md). Read it first.

Workflow, Makefile, `.tool-versions`, YAML quoting and Dependabot rules come from the `repo-standards` and `dependabot-auto-merge` skills. They are not repeated here.

## Python

- Formatting: black, line length 100. Linting: flake8, max line length 120.
- A script that uses `awslib` goes in `aws-multi/scripts/`, named `<verb>_<aws client>_<object>.py` (e.g. `list_apigateway_custom_domains.py`). Start from `_base_file_templates/`.
- Other scripts stay in their service folder and use only the root project dependencies (`pyproject.toml`). Add a dependency there rather than installing it globally.
- Lambda runtimes: use a supported runtime (`python3.14` in templates checked by cfn-lint until it knows `python3.15`).

## Aliases

- Add an alias to both `.aliases` and `.aliases-macos`.
- `awslib` scripts: `alias aws-...='_aws_multi <script>.py'`. Other Python scripts: `alias aws-...='_aws_tools <Service>/<script>.py'`.

## Notes and docs

- A service with notes only becomes `_<Service>.md` at the root, not a folder with a single README.
- Keep instructions and documentation brief and actionable. Show `make <target>` rather than the command behind it.

## Git and security

- Atomic commits with present-tense messages.
- Never commit secrets, build artifacts, `.venv/`, `cdk.out/` or `node_modules/`.
