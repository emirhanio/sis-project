# Installation Guide

This guide installs and runs the Student Information System (SIS) on a
fresh Ubuntu machine.

## 1. Requirements

| Tool | Version | Needed for |
|---|---|---|
| Ubuntu | 24.04 or newer | operating system |
| Docker Engine | 24 or newer | running the containers |
| Git | any | cloning the repository |
| ShellCheck | any (optional) | checking the scripts |

You do **not** need a C++ compiler, CMake, libpqxx or GoogleTest on the
host. The application and the tests are built inside Docker.

## 2. Install Docker

    sudo apt update
    sudo apt install -y git curl
    curl -fsSL https://get.docker.com | sudo sh
    sudo usermod -aG docker "$USER"

Log out and log in again so the group change takes effect, then check:

    docker run --rm hello-world

## 3. Get the code

    git clone https://github.com/emirhanio/sis-project.git
    cd sis-project

## 4. Configure

    cp .env.example .env
    nano .env

Change at least `POSTGRES_PASSWORD`. The `.env` file is ignored by Git, so
the password is never committed.

| Variable | Default | Meaning |
|---|---|---|
| `POSTGRES_USER` | `sis_user` | database user |
| `POSTGRES_PASSWORD` | `change_me` | database password |
| `POSTGRES_DB` | `sis_db` | database name |
| `NETWORK_NAME` | `sis-net` | private Docker network |
| `VOLUME_NAME` | `sis-db-data` | named volume for the data |
| `DB_CONTAINER` | `sis-db` | PostgreSQL container name |
| `APP_CONTAINER` | `sis-app` | application container name |
| `DOCKERHUB_USER` | `hasanemirhan` | Docker Hub account |
| `APP_IMAGE` | `sis-project-app` | image name |
| `APP_TAG` | `latest` | image tag used by the scripts |

## 5. Start

    ./scripts/start.sh

The first run downloads the PostgreSQL and Ubuntu images and compiles the
application, so it takes a few minutes. Later runs are much faster.

`start.sh` is safe to run more than once. It ends by running `list`, so if
you see `No students found.` (or a list of students) everything works.

## 6. Check the installation

    ./scripts/status.sh
    ./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
    ./sis list
    ./scripts/test.sh

`status.sh` should show `sis-db` as running and PostgreSQL as accepting
connections. `test.sh` should end with `100% tests passed`.

## 7. Stop or remove

    ./scripts/stop.sh     # stops everything, keeps the data
    ./scripts/reset.sh    # removes everything, including all data

## 8. Using the published image

The image is also available on Docker Hub:

    docker pull hasanemirhan/sis-project-app:v1.0

`start.sh` builds the image from source, so this step is only needed if you
want to use the published image directly.

## 9. Troubleshooting

| Problem | Solution |
|---|---|
| `permission denied ... docker.sock` | Your user is not in the `docker` group. Run `sudo usermod -aG docker "$USER"`, then log out and in. |
| `.env not found` | Run `cp .env.example .env`. |
| `Database is not running` | Run `./scripts/start.sh` before `./sis`. |
| `PostgreSQL did not become ready in 30 seconds` | Check the logs with `docker logs sis-db`. |
| `Cannot connect to the database` | Run `./scripts/status.sh`. If the password in `.env` was changed after the first start, run `./scripts/reset.sh` (deletes data) and start again. |
| `docker push` is denied | Log in with `docker login -u <DOCKERHUB_USER>` using an access token. |
