#!/usr/bin/env bash
# test.sh - runs the unit and integration tests inside Docker.
# Tests are built in the same Ubuntu 24.04 environment as the application
# image and run against a temporary PostgreSQL container on a temporary
# network, so the real database and its data are never touched.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

TEST_IMAGE="sis-project-tests"
TEST_NETWORK="sis-test-net"
TEST_DB_CONTAINER="sis-test-db"
TEST_DB_NAME="sis_test"
TEST_DB_USER="test"
TEST_DB_PASSWORD="test"

log()  { printf '[test] %s\n' "$*"; }
fail() { printf '[test][ERROR] %s\n' "$*" >&2; exit 1; }

remove_test_resources() {
    docker rm -f -v "${TEST_DB_CONTAINER}" >/dev/null 2>&1 || true
    docker network rm "${TEST_NETWORK}" >/dev/null 2>&1 || true
}

cleanup() {
    local exit_code=$?
    remove_test_resources
    if [[ ${exit_code} -ne 0 ]]; then
        log "Failed with exit code ${exit_code}."
    fi
}
trap cleanup EXIT

build_tests() {
    log "Building test image ${TEST_IMAGE}..."
    docker build --target test -t "${TEST_IMAGE}" "${PROJECT_ROOT}"
}

start_test_db() {
    remove_test_resources
    docker network create "${TEST_NETWORK}" >/dev/null
    log "Starting temporary PostgreSQL container ${TEST_DB_CONTAINER}..."
    docker run -d \
        --name "${TEST_DB_CONTAINER}" \
        --network "${TEST_NETWORK}" \
        -e POSTGRES_USER="${TEST_DB_USER}" \
        -e POSTGRES_PASSWORD="${TEST_DB_PASSWORD}" \
        -e POSTGRES_DB="${TEST_DB_NAME}" \
        postgres:latest >/dev/null

    local retries=30
    until docker exec "${TEST_DB_CONTAINER}" pg_isready -h localhost -U "${TEST_DB_USER}" -d "${TEST_DB_NAME}" >/dev/null 2>&1; do
        retries=$((retries - 1))
        if [[ ${retries} -le 0 ]]; then
            fail "Test database did not become ready in 30 seconds."
        fi
        sleep 1
    done
    log "Test database is ready."
}

run_tests() {
    log "Running tests..."
    docker run --rm \
        --network "${TEST_NETWORK}" \
        -e DB_HOST="${TEST_DB_CONTAINER}" \
        -e DB_PORT=5432 \
        -e DB_NAME="${TEST_DB_NAME}" \
        -e DB_USER="${TEST_DB_USER}" \
        -e DB_PASSWORD="${TEST_DB_PASSWORD}" \
        "${TEST_IMAGE}"
}

main() {
    command -v docker >/dev/null 2>&1 || fail "docker is not installed"
    build_tests
    start_test_db
    run_tests
    log "All tests passed."
}

main "$@"
