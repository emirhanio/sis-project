# Student Information System (SIS)

[![CI](https://github.com/emirhanio/sis-project/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/emirhanio/sis-project/actions/workflows/ci.yml)

A command-line Student Information System written in C++. It runs in Docker
containers and stores data in PostgreSQL using libpqxx. Containers are
managed with Bash scripts (no Docker Compose).

**Docker Hub:** [hasanemirhan/sis-project-app](https://hub.docker.com/r/hasanemirhan/sis-project-app)

**Documentation:** [INSTALL.md](INSTALL.md) · [MANUAL.md](MANUAL.md)

## Features

- Add, list, update and delete students (ID, name, surname, department, email)
- PostgreSQL access with libpqxx; every write runs in a transaction with
  rollback on error
- Input validation with clear error messages
- Logging of every operation and error to `logs/sis.log`
- 16 unit and integration tests (GoogleTest), run in Docker
- GitHub Actions CI: shellcheck, image build and tests on every push and PR

## Architecture

                 private bridge network: sis-net
     +-------------------+               +-------------------+
     |  sis-app          |   SQL (5432)  |  sis-db           |
     |  C++ CLI          | ------------> |  postgres:latest  |
     |  (libpqxx)        |               |                   |
     +-------------------+               +---------+---------+
                                                   |
                                         named volume: sis-db-data

- **sis-db**: official PostgreSQL image. Data is stored in a named volume, so
  it survives container restarts.
- **sis-app**: the C++ CLI, built from this repository's multi-stage
  Dockerfile (build, test and runtime stages). It reaches the database by its
  container name on the private network. The database port is not published
  to the host.

## Quick start

    git clone https://github.com/emirhanio/sis-project.git
    cd sis-project
    cp .env.example .env        # change POSTGRES_PASSWORD
    ./scripts/start.sh
    ./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
    ./sis list
    ./scripts/stop.sh

See [INSTALL.md](INSTALL.md) for requirements and troubleshooting and
[MANUAL.md](MANUAL.md) for all commands.

## Scripts

| Script | What it does |
|---|---|
| `scripts/start.sh` | Creates network and volume, starts PostgreSQL, waits with `pg_isready`, builds the image and runs `list`. Safe to run more than once. |
| `scripts/stop.sh` | Stops and removes the containers and the network. Keeps the data. |
| `scripts/status.sh` | Shows containers, database readiness, network, volume and image. |
| `scripts/reset.sh` | Removes containers, network and the data volume (asks first). |
| `scripts/test.sh` | Runs all tests in Docker against a temporary database. |
| `scripts/push.sh` | Builds and pushes the image to Docker Hub. |
| `./sis` | Runs a CLI command in a temporary container, e.g. `./sis list`. |

All scripts use `set -euo pipefail`, a cleanup `trap`, read settings from
`.env` and are shellcheck clean.

## Tests

    ./scripts/test.sh

- 8 unit tests for input validation
- 8 integration tests for the database layer, including a rollback test
- Tests are built in the Dockerfile's test stage and run against a
  temporary PostgreSQL container, so real data is never touched

## Project structure

    .
    ├── include/              headers (student, validation, logger, database)
    ├── src/                  sources and main.cpp
    ├── tests/                GoogleTest unit and integration tests
    ├── scripts/              start, stop, status, reset, push, test
    ├── sis                   CLI wrapper
    ├── Dockerfile            multi-stage: build, test, runtime
    ├── CMakeLists.txt
    ├── .env.example
    └── .github/workflows/    CI pipeline

## Docker image

| Tag | Description |
|---|---|
| `latest` | Most recent build |
| `v1.0` | Final release: CRUD, tests, CI |
| `v0.2` | Week 2: Docker and Bash orchestration |

    docker pull hasanemirhan/sis-project-app:latest

## Branch strategy

- `main`: stable releases (`v1.0`)
- `develop`: integration branch
- `feature/*`: one branch per task, merged into `develop` via Pull Request

## Project status

- [x] Week 1: repository, project board, script and Dockerfile skeletons
- [x] Week 2: Docker containers, Bash orchestration, Docker Hub image
- [x] Week 3: CRUD with libpqxx, tests, CI, documentation, release v1.0

## License

MIT, see [LICENSE](LICENSE).
