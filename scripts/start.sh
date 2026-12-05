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
start_db() {
    local db_image="${DB_IMAGE:-postgres:latest}"

    if [[ "$(docker inspect -f '{{.State.Running}}' "${DB_CONTAINER}" 2>/dev/null)" == "true" ]]; then
        log "Container ${DB_CONTAINER} is already running."
    elif docker container inspect "${DB_CONTAINER}" >/dev/null 2>&1; then
        docker start "${DB_CONTAINER}" >/dev/null
        log "Container ${DB_CONTAINER} started again."
    else
        docker run -d \
            --name "${DB_CONTAINER}" \
            --network "${NETWORK_NAME}" \
            -v "${VOLUME_NAME}:/var/lib/postgresql" \
            -e POSTGRES_USER="${POSTGRES_USER}" \
            -e POSTGRES_PASSWORD="${POSTGRES_PASSWORD}" \
            -e POSTGRES_DB="${POSTGRES_DB}" \
            "${db_image}" >/dev/null
        log "Container ${DB_CONTAINER} created from ${db_image}."
    fi
}
wait_for_db() {
    local retries=30
    log "Waiting for PostgreSQL to be ready..."
    until docker exec "${DB_CONTAINER}" pg_isready -h localhost -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null 2>&1; do
        retries=$((retries - 1))
        if [[ ${retries} -le 0 ]]; then
            fail "PostgreSQL did not become ready in 30 seconds."
        fi
        sleep 1
    done
    log "PostgreSQL is ready."
}
image_ref() { printf '%s/%s:%s' "${DOCKERHUB_USER}" "${APP_IMAGE}" "${APP_TAG}"; }

build_app() {
    log "Building image $(image_ref)..."
    docker build -t "$(image_ref)" "${PROJECT_ROOT}"
    log "Image $(image_ref) is ready."
}
run_app() {
    docker rm -f "${APP_CONTAINER}" >/dev/null 2>&1 || true
    log "Running application container ${APP_CONTAINER}..."
    docker run --rm \
        --name "${APP_CONTAINER}" \
        --network "${NETWORK_NAME}" \
        -e DB_HOST="${DB_CONTAINER}" \
        -e DB_PORT=5432 \
        -e DB_NAME="${POSTGRES_DB}" \
        -e DB_USER="${POSTGRES_USER}" \
        -e DB_PASSWORD="${POSTGRES_PASSWORD}" \
        "$(image_ref)" --help
    log "Application container ran successfully."
}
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
