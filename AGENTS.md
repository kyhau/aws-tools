# AGENTS.md

Scripts, CloudFormation templates, CDK apps and notes for building with AWS. See [README.md](README.md).

## Layout

| Path | Contents |
|------|----------|
| `aws-multi/` | Self-contained uv project. `awslib/` is the package (`awslib.aws.AwsApiHelper` runs a call across all profiles in `~/.aws` and all regions). `scripts/` holds every script that uses `awslib`. Own `Makefile` and tests. |
| `<Service>/` (e.g. `EC2/`, `Lambda/`) | Scripts, templates and notes for one AWS service. Python scripts here do not use `awslib`. |
| `<Service>/cfn/*.yaml` | CloudFormation templates, checked by cfn-lint. |
| `Bedrock/cdk/*`, `CodeArtifact/cdk/*`, `ElastiCache-Redis/cdk/*`, `OpenSearch/cdk/*`, `SecretsManager/cdk/*` | CDK apps, each with its own `Makefile`, `requirements.txt` and build workflow. |
| `_<Name>.md` | Notes for a service with no scripts. |
| `_base_file_templates/` | Starting point for a new `awslib` script. |
| `.aliases`, `.aliases-macos` | Shell aliases. `_aws_multi` and `_aws_tools` run a script with `uv run` in the right project. |

## Commands

Two uv projects share the root [`.tool-versions`](.tool-versions) (Python 3.14+):

- Root `Makefile` (everything outside `aws-multi`): `make setup-init`, `make lint` (yamllint on `.github/`, cfn-lint on `*/cfn/*.yaml`), `make help`.
- `aws-multi/Makefile`: `make -C aws-multi setup-init`, `lint`, `test-with-coverage` (80% gate), `pre-commit`, `build`.
- CDK apps: `make lint-python`, `make install-cdk`, `make synth` from the app folder.

Run uv through these targets or the alias helpers. They set `UV_PROJECT_ENVIRONMENT` to the project `.venv`; a global value in the shell would otherwise be used and synced.

`requirements-cli.txt` is a list of CLI tools installed with `pip3 install -r`, not part of either uv project.

## Conventions and standards

Coding standards, script naming and git rules are in [.github/copilot-instructions.md](.github/copilot-instructions.md). Read it before editing.

## CI and dependencies

- Workflows call the Makefile targets: `aws-multi-build.yml`, `lint.yaml`, one build workflow per CDK area, `secrets-scan.yml` (Gitleaks, TruffleHog), `codeql-analysis.yml`, `snyk.yml`.
- Dependabot opens weekly pull requests (github-actions, uv, pip, docker). Patch and minor updates auto-merge once the required secrets scan checks pass; major and docker updates need manual review. Repository settings are managed in `kyhau/github-management`.

## Agent skills

Use personal, organisation and global skills when the task matches. Repo-specific triggers:

| Skill | When |
|-------|------|
| `repo-standards` | Editing `.github/workflows`, YAML, a Makefile, or `.tool-versions` |
| `dependabot-auto-merge` | Changing `.github/dependabot.yml` or `dependabot-auto-merge.yml` |
| `python-cdk-project` | Adding or restructuring a CDK app or a uv Makefile |
| `context-maintenance` | Changing `AGENTS.md`, `CLAUDE.md`, Copilot instructions, Cursor rules or Kiro steering |
