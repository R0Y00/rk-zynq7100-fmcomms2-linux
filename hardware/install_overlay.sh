#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "${BASH_SOURCE[0]%/*}" && pwd)"
HDL_DIR="${1:-}"
BOARD_DIR="${SCRIPT_DIR}/board-files"

fail() {
	echo "ERROR: $*" >&2
	exit 1
}

[[ -n "${HDL_DIR}" ]] || fail "usage: $0 /path/to/adi-hdl"
[[ -d "${HDL_DIR}/projects/fmcomms2/common" ]] || fail "not an ADI HDL checkout: ${HDL_DIR}"
[[ -f "${BOARD_DIR}/ps_reference.tcl" ]] || fail "missing ${BOARD_DIR}/ps_reference.tcl"
[[ -f "${BOARD_DIR}/system_constr.xdc" ]] || fail "missing ${BOARD_DIR}/system_constr.xdc"

TARGET="${HDL_DIR}/projects/fmcomms2/z7100"
if [[ -e "${TARGET}" && "${Z7100_OVERWRITE_HDL_OVERLAY:-0}" != "1" ]]; then
	fail "${TARGET} already exists; set Z7100_OVERWRITE_HDL_OVERLAY=1 to replace overlay files"
fi

mkdir -p "${HDL_DIR}/projects/common/z7100" "${TARGET}"
cp "${SCRIPT_DIR}/projects/common/z7100/z7100_system_bd.tcl" \
	"${HDL_DIR}/projects/common/z7100/"
cp "${SCRIPT_DIR}"/projects/fmcomms2/z7100/* "${TARGET}/"
cp "${BOARD_DIR}/system_constr.xdc" "${TARGET}/"
cp "${BOARD_DIR}/ps_reference.tcl" "${HDL_DIR}/"

echo "Installed RK-ZYNQ7100 FMCOMMS2 overlay into ${HDL_DIR}"
