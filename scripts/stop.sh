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
stop_containers() {
    local container
    for container in "${APP_CONTAINER}" "${DB_CONTAINER}"; do
        if docker container inspect "${container}" >/dev/null 2>&1; then
            docker stop "${container}" >/dev/null
            docker rm "${container}" >/dev/null
            log "Container ${container} stopped and removed."
        else
            log "Container ${container} does not exist, skipping."
        fi
    done
}

remove_network() {
    if docker network inspect "${NETWORK_NAME}" >/dev/null 2>&1; then
        docker network rm "${NETWORK_NAME}" >/dev/null
        log "Network ${NETWORK_NAME} removed."
    else
        log "Network ${NETWORK_NAME} does not exist, skipping."
    fi
}

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env
    stop_containers
    remove_network
    log "Done."
}

main "$@"
