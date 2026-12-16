#!/usr/bin/env bash
# push.sh - builds the application image and pushes it to Docker Hub.
# Usage: ./scripts/push.sh [version]   e.g. ./scripts/push.sh v1.0
# Without a version only APP_TAG (latest) is pushed.
# Log in first with: docker login -u <DOCKERHUB_USER>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

log()  { printf '[push] %s\n' "$*"; }
fail() { printf '[push][ERROR] %s\n' "$*" >&2; exit 1; }

cleanup() {
    local exit_code=$?
    if [[ ${exit_code} -ne 0 ]]; then
        log "Failed with exit code ${exit_code}."
        log "If docker push was denied, log in first: docker login -u ${DOCKERHUB_USER:-<user>}"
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

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    load_env

    local version="${1:-}"
    if [[ -n "${version}" && ! "${version}" =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ ]]; then
        fail "Version must look like v1.0 or v1.0.1, got '${version}'."
    fi

    local repo="${DOCKERHUB_USER}/${APP_IMAGE}"
    log "Building ${repo}:${APP_TAG}..."
    docker build -t "${repo}:${APP_TAG}" "${PROJECT_ROOT}"

    log "Pushing ${repo}:${APP_TAG}..."
    docker push "${repo}:${APP_TAG}"

    if [[ -n "${version}" ]]; then
        docker tag "${repo}:${APP_TAG}" "${repo}:${version}"
        log "Pushing ${repo}:${version}..."
        docker push "${repo}:${version}"
    fi

    log "Done: https://hub.docker.com/r/${repo}"
}

main "$@"
