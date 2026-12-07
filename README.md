# Student Information System (SIS)

A command-line Student Information System written in C++. It runs in Docker
containers and stores data in PostgreSQL. Containers are managed with Bash
scripts (no Docker Compose).

**Docker Hub:** [hasanemirhan/sis-project-app](https://hub.docker.com/r/hasanemirhan/sis-project-app)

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
  Dockerfile. It reaches the database by its container name on the private
  network. The database port is not published to the host.

## Requirements

- Ubuntu (tested on 24.04)
- Docker

## Quick start

    git clone https://github.com/emirhanio/sis-project.git
    cd sis-project
    cp .env.example .env        # change POSTGRES_PASSWORD
    ./scripts/start.sh
    ./sis --help
    ./scripts/status.sh
    ./scripts/stop.sh

## Scripts

| Script | What it does |
|---|---|
| `scripts/start.sh` | Creates network and volume, starts PostgreSQL, waits with `pg_isready`, builds and runs the app image. Safe to run more than once. |
| `scripts/stop.sh` | Stops and removes the containers and the network. Keeps the volume (data). |
| `scripts/status.sh` | Shows containers, database readiness, network, volume and image. |
| `./sis` | Runs a CLI command in a temporary container, e.g. `./sis list`. |

## Docker image

| Tag | Description |
|---|---|
| `latest` | Most recent build |
| `v0.2` | Week 2: Docker and Bash orchestration |

    docker pull hasanemirhan/sis-project-app:latest

## Branch strategy

- `main`: stable releases
- `develop`: integration branch
- `feature/*`: one branch per task, merged into `develop` via Pull Request

## Project status

- [x] Week 1: repository, project board, script and Dockerfile skeletons
- [x] Week 2: Docker containers, Bash orchestration, Docker Hub image
- [ ] Week 3: CRUD with libpqxx, tests, CI, documentation

## License

MIT, see [LICENSE](LICENSE).
