# User Manual

The Student Information System (SIS) stores students in PostgreSQL and is
used from the command line. Start the system first:

    ./scripts/start.sh

## Commands

All commands are run with `./sis`. Each command runs in a short-lived
container that connects to the database over the private network.

### add: add a new student

    ./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu

Output: `Student 1001 added.` All five options are required.

### list: show all students

    ./sis list

Output (sorted by ID):

    ID       NAME            SURNAME         DEPT     EMAIL
    1001     Ali             Yilmaz          CSE      ali@school.edu

If the table is empty: `No students found.`

### update: change one or more fields

    ./sis update --id 1001 --email ali.yilmaz@school.edu
    ./sis update --id 1001 --name Ahmet --dept EE

`--id` is required. Give at least one of `--name`, `--surname`, `--dept`,
`--email`. Fields that are not given keep their old value.

### delete: remove a student

    ./sis delete --id 1001

Output: `Student 1001 deleted.`

### help

    ./sis --help

## Field rules

| Field | Option | Rules |
|---|---|---|
| ID | `--id` | digits only, 1 to 9 digits, greater than 0, unique |
| Name | `--name` | not empty, at most 50 characters, no digits |
| Surname | `--surname` | not empty, at most 50 characters, no digits |
| Department | `--dept` | not empty, at most 50 characters |
| Email | `--email` | valid address like `name@domain.tld`, at most 100 characters, unique |

Names with spaces must be quoted: `--name "Ali Can"`.

## Error messages

Errors are printed to standard error and the command exits with code `1`.
Successful commands exit with code `0`.

| Message | Meaning |
|---|---|
| `Missing required option --email.` | A required option was not given. |
| `Unknown option --mail.` | Misspelled or unsupported option. |
| `ID must contain only digits: 'abc'.` | The ID is not a number. |
| `Invalid email address: 'bad'.` | The email does not look like an address. |
| `Name must not contain digits.` | Names and surnames cannot contain numbers. |
| `A student with this ID or email already exists.` | ID and email must be unique. |
| `No student with ID 9999.` | update or delete for a student that does not exist. |
| `Nothing to update. ...` | update was called without any field to change. |
| `Cannot connect to the database: ...` | PostgreSQL is not reachable. Run `./scripts/status.sh`. |

Every write runs inside a database transaction. If anything fails, the
whole change is rolled back and the data stays as it was.

## Logs

Every operation and error is appended to `logs/sis.log`:

    2026-12-15 19:02:11 [INFO] add id=1001
    2026-12-15 19:02:40 [ERROR] No student with ID 9999.

View the latest entries with:

    tail -n 20 logs/sis.log

## Scripts

| Script | What it does |
|---|---|
| `./scripts/start.sh` | Creates the network and volume, starts PostgreSQL, waits with `pg_isready`, builds the image and runs `list`. Safe to run more than once. |
| `./scripts/stop.sh` | Stops and removes the containers and the network. Keeps the data. |
| `./scripts/status.sh` | Shows containers, database readiness, network, volume and image. |
| `./scripts/reset.sh` | Removes containers, network **and all data**. Asks for confirmation; `--yes` skips it. |
| `./scripts/test.sh` | Runs the 16 unit and integration tests in Docker against a temporary database. |
| `./scripts/push.sh [version]` | Builds and pushes the image to Docker Hub, e.g. `./scripts/push.sh v1.0`. |

## Data persistence

Student data is stored in the Docker volume `sis-db-data`.
`stop.sh` keeps it, so the data is still there after `start.sh`.
Only `reset.sh` deletes it.

## Example session

    ./scripts/start.sh
    ./sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@school.edu
    ./sis add --id 1002 --name Ayse --surname Kaya --dept EE --email ayse@school.edu
    ./sis list
    ./sis update --id 1001 --email ali.yilmaz@school.edu
    ./sis delete --id 1002
    ./sis list
    ./scripts/stop.sh
