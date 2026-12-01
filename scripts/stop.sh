#!/usr/bin/env bash
# stop.sh - stops and removes the containers and the network.
# The data volume is kept (reset.sh removes it).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

log()  { printf '[stop] %s\n' "$*"; }
fail() { printf '[stop][ERROR] %s\n' "$*" >&2; exit 1; }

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

stop_containers() { log "TODO (Week 2): stop and remove ${APP_CONTAINER} and ${DB_CONTAINER}"; }
remove_network()  { log "TODO (Week 2): remove network ${NETWORK_NAME}"; }

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env
    stop_containers
    remove_network
    log "Done."
}

main "$@"
