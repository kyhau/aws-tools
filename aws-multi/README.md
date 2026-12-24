# aws-multi

[![AWS Multi Build](https://github.com/kyhau/aws-tools/actions/workflows/aws-multi-build.yml/badge.svg)](https://github.com/kyhau/aws-tools/actions/workflows/aws-multi-build.yml)
[![Codecov](https://codecov.io/gh/kyhau/aws-tools/branch/main/graph/badge.svg)](https://codecov.io/gh/kyhau/aws-tools)
![Python Version](https://img.shields.io/badge/python-3.14%20%7C%203.15-blue)

Scripts that run AWS queries across all profiles in `~/.aws` and all regions, and `awslib`, the package they use.

- `awslib/` - the package. `awslib.aws.AwsApiHelper` runs a call for every profile and region, with pagination and handling of auth and expired-credential errors.
- `scripts/` - list, lookup, query and run scripts. Names are `<verb>_<aws client>_<object>.py`, for example `list_apigateway_custom_domains.py`.
- `tests/` - tests for `awslib` (80% branch coverage gate).

Supports Python 3.14 and above. The development versions of Python and uv are in the repository's root [`.tool-versions`](../.tool-versions).

## Setup

Requires [uv](https://docs.astral.sh/uv/).

```bash
make setup-init                                       # create .venv and install all dependencies
uv run python scripts/list_ec2_instances.py --help    # run a script
```

Run `make help` for all targets:

| Target | What it does |
|---|---|
| `make setup-init` | First-time setup: create `.venv`, lock, install all dependency groups |
| `make install-python-deps` | Install all dependency groups |
| `make lock-python` | Regenerate `uv.lock` from `pyproject.toml` |
| `make update-python-deps` | Update dependencies to the latest compatible versions |
| `make update-uv` | Update uv, check it against `pyproject.toml`, pin it in `.tool-versions` |
| `make lint` | Run flake8 |
| `make test` | Run the tests |
| `make test-with-coverage` | Run the tests with branch coverage and an 80% gate |
| `make pre-commit` | Format, lint and test (run before committing) |
| `make build` | Build the package |
| `make clean` / `make clean-all` | Remove artifacts / also remove `.venv` |

## Writing a new script

Start from [`_base_file_templates/simple_aws_service_wrapper_all_accounts_regions.py`](../_base_file_templates/simple_aws_service_wrapper_all_accounts_regions.py): subclass `AwsApiHelper`, implement `process_request`, and call `start()`.

```python
from awslib.aws import AwsApiHelper


class Helper(AwsApiHelper):
    def process_request(self, session, account_id, region, kwargs):
        client = session.client("ec2", region_name=region)
        for item in self.paginate(client, "describe_vpcs", kwargs):
            print(account_id, region, item["VpcId"])


Helper().start(profile=None, region="all", service="ec2", kwargs={})
```

Other modules: `awslib.date_time`, `awslib.file_io`, `awslib.logger`, `awslib.selector` (interactive prompts) and `awslib.ser` (JSON serialisation).
