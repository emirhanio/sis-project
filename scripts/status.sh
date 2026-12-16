#!/usr/bin/env bash
# status.sh - shows the status of the SIS containers, database, network,
# volume and application image. It only reads, it never changes anything.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

fail()    { printf '[status][ERROR] %s\n' "$*" >&2; exit 1; }
section() { printf '\n== %s ==\n' "$*"; }

load_env() {
    [[ -f "${ENV_FILE}" ]] || fail ".env not found. Run: cp .env.example .env"
    set -a
    # shellcheck source=/dev/null
    source "${ENV_FILE}"
    set +a
}

image_ref() { printf '%s/%s:%s' "${DOCKERHUB_USER}" "${APP_IMAGE}" "${APP_TAG}"; }

show_containers() {
    section "Containers"
    docker ps -a \
        --filter "name=^${DB_CONTAINER}$" \
        --filter "name=^${APP_CONTAINER}$" \
        --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'
    echo "(${APP_CONTAINER} only exists while a command runs; use ./sis)"
}

show_database() {
    section "Database"
    if docker exec "${DB_CONTAINER}" pg_isready -h localhost -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null 2>&1; then
        echo "PostgreSQL is accepting connections."
    else
        echo "PostgreSQL is not ready (container stopped or missing)."
    fi
}

show_network() {
    section "Network"
    if docker network inspect "${NETWORK_NAME}" >/dev/null 2>&1; then
        docker network inspect -f '{{.Name}} ({{.Driver}}), connected: {{range .Containers}}{{.Name}} {{end}}' "${NETWORK_NAME}"
    else
        echo "${NETWORK_NAME} does not exist."
    fi
}

show_volume() {
    section "Volume"
    if docker volume inspect "${VOLUME_NAME}" >/dev/null 2>&1; then
        echo "${VOLUME_NAME} exists."
    else
        echo "${VOLUME_NAME} does not exist."
    fi
}

show_image() {
    section "Application image"
    if docker image inspect "$(image_ref)" >/dev/null 2>&1; then
        docker image ls "$(image_ref)" --format '{{.Repository}}:{{.Tag}}  {{.Size}}  created {{.CreatedSince}}'
    else
        echo "$(image_ref) has not been built yet."
    fi
}

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env
    show_containers
    show_database
    show_network
    show_volume
    show_image
}

main "$@"
