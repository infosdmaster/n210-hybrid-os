#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
docker build -t n210-hybrid-builder "${SCRIPT_DIR}"
docker run --rm --privileged -v "${SCRIPT_DIR}:/work" n210-hybrid-builder
