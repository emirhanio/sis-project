#!/usr/bin/env bash
# reset.sh - removes everything start.sh created: containers, network and
# the data volume. ALL STUDENT DATA IS DELETED.
# Usage: ./scripts/reset.sh [--yes]   (--yes skips the confirmation)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

log()  { printf '[reset] %s\n' "$*"; }
fail() { printf '[reset][ERROR] %s\n' "$*" >&2; exit 1; }

cleanup() {
    local exit_code=$?
    if [[ ${exit_code} -ne 0 ]]; then
        log "Failed with exit code ${exit_code}."
    fi
}
trap cleanup EXIT

load_env() {
    [[ -f "${ENV_FILE}" ]] || fail ".env not found. Run: cp .env.example .env"
    set -a
    # shellcheck source=/dev/null
    source "${ENV_FILE}"
    set +a
}

confirm() {
    if [[ "${1:-}" == "--yes" || "${1:-}" == "-y" ]]; then
        return
    fi
    [[ -t 0 ]] || fail "No terminal to confirm. Run with --yes to reset without asking."
    local answer
    read -r -p "This deletes all student data in volume ${VOLUME_NAME}. Continue? [y/N] " answer
    [[ "${answer}" == "y" || "${answer}" == "Y" ]] || fail "Reset cancelled."
}

remove_volume() {
    if docker volume inspect "${VOLUME_NAME}" >/dev/null 2>&1; then
        docker volume rm "${VOLUME_NAME}" >/dev/null
        log "Volume ${VOLUME_NAME} removed."
    else
        log "Volume ${VOLUME_NAME} does not exist, skipping."
    fi
}

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env
    confirm "${1:-}"
    "${SCRIPT_DIR}/stop.sh"
    remove_volume
    log "Done. Run ./scripts/start.sh to start from scratch."
}

main "$@"
