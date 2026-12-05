#!/usr/bin/env bash
# start.sh - creates network and volume, starts PostgreSQL, waits for it,
# builds the application image and runs the application container.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

log()  { printf '[start] %s\n' "$*"; }
fail() { printf '[start][ERROR] %s\n' "$*" >&2; exit 1; }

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

create_network() {
    if docker network inspect "${NETWORK_NAME}" >/dev/null 2>&1; then
        log "Network ${NETWORK_NAME} already exists."
    else
        docker network create "${NETWORK_NAME}" >/dev/null
        log "Network ${NETWORK_NAME} created."
    fi
}

create_volume() {
    if docker volume inspect "${VOLUME_NAME}" >/dev/null 2>&1; then
        log "Volume ${VOLUME_NAME} already exists."
    else
        docker volume create "${VOLUME_NAME}" >/dev/null
        log "Volume ${VOLUME_NAME} created."
    fi
}
start_db()       { log "TODO (Week 2): start PostgreSQL container ${DB_CONTAINER}"; }
wait_for_db()    { log "TODO (Week 2): wait for database with pg_isready"; }
build_app()      { log "TODO (Week 2): build image ${APP_IMAGE}:${APP_TAG}"; }
run_app()        { log "TODO (Week 2): run container ${APP_CONTAINER}"; }

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env
    create_network
    create_volume
    start_db
    wait_for_db
    build_app
    run_app
    log "Done."
}

main "$@"
