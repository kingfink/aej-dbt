#!/usr/bin/env bash
set -euo pipefail

# Keep tools and managed Python outside the sandbox's unreadable home directory.
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh
export UV_PYTHON_INSTALL_DIR=/usr/local/share/uv/python
export UV_CACHE_DIR=.uv-cache
export UV_INDEX_URL=https://pypi.org/simple

uv sync --locked --python 3.13
bash scripts/install-dbt-fusion /usr/local/bin
bash scripts/dbt-deps
