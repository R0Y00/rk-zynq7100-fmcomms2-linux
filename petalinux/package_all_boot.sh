#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "${SCRIPT_DIR}/package_sd_boot.sh" "${PROJECT_ROOT}"
bash "${SCRIPT_DIR}/package_qspi_emmc.sh" "${PROJECT_ROOT}" \
	"${SCRIPT_DIR}/../out/qspi_emmc" "${SCRIPT_DIR}/../out/sd_boot"

echo
echo "One build packaged for both boot sources:"
echo "  ${SCRIPT_DIR}/../out/sd_boot"
echo "  ${SCRIPT_DIR}/../out/qspi_emmc"
