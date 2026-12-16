#include "database.h"

#include <cstdlib>

namespace {

std::string requireEnv(const char* name) {
    const char* value = std::getenv(name);
    if (value == nullptr || *value == '\0') {
        throw std::runtime_error(std::string("Environment variable ") + name + " is not set.");
    }
    return value;
}

}  // namespace

Database Database::fromEnvironment() {
    const std::string connectionString =
        "host=" + requireEnv("DB_HOST") +
        " port=" + requireEnv("DB_PORT") +
        " dbname=" + requireEnv("DB_NAME") +
        " user=" + requireEnv("DB_USER") +
        " password=" + requireEnv("DB_PASSWORD") +
        " connect_timeout=5";
    return Database(connectionString);
}

Database::Database(const std::string& connectionString) : connection_(connectionString) {}

void Database::ensureSchema() {
    pqxx::work tx(connection_);
    tx.exec(
        "CREATE TABLE IF NOT EXISTS students ("
        "  id          INTEGER PRIMARY KEY,"
        "  name        VARCHAR(50)  NOT NULL,"
        "  surname     VARCHAR(50)  NOT NULL,"
        "  department  VARCHAR(50)  NOT NULL,"
        "  email       VARCHAR(100) NOT NULL UNIQUE,"
        "  created_at  TIMESTAMP    NOT NULL DEFAULT now()"
        ")");
    tx.commit();
}

void Database::addStudent(const Student& student) {
    pqxx::work tx(connection_);
    tx.exec_params(
        "INSERT INTO students (id, name, surname, department, email) "
        "VALUES ($1, $2, $3, $4, $5)",
        student.id, student.name, student.surname, student.department, student.email);
    tx.commit();
}

std::vector<Student> Database::listStudents() {
    pqxx::read_transaction tx(connection_);
    const pqxx::result rows = tx.exec(
        "SELECT id, name, surname, department, email FROM students ORDER BY id");

    std::vector<Student> students;
    students.reserve(rows.size());
    for (const auto& row : rows) {
        Student s;
        s.id = row["id"].as<int>();
        s.name = row["name"].as<std::string>();
        s.surname = row["surname"].as<std::string>();
        s.department = row["department"].as<std::string>();
        s.email = row["email"].as<std::string>();
        students.push_back(s);
    }
    return students;
}

void Database::updateStudent(int id, const StudentUpdate& update) {
    pqxx::work tx(connection_);
    const pqxx::result result = tx.exec_params(
        "UPDATE students SET "
        "  name       = COALESCE($2, name),"
        "  surname    = COALESCE($3, surname),"
        "  department = COALESCE($4, department),"
        "  email      = COALESCE($5, email) "
        "WHERE id = $1",
        id, update.name, update.surname, update.department, update.email);
    if (result.affected_rows() == 0) {
        throw NotFoundError("No student with ID " + std::to_string(id) + ".");
    }
    tx.commit();
}

void Database::deleteStudent(int id) {
    pqxx::work tx(connection_);
    const pqxx::result result = tx.exec_params("DELETE FROM students WHERE id = $1", id);
    if (result.affected_rows() == 0) {
        throw NotFoundError("No student with ID " + std::to_string(id) + ".");
    }
    tx.commit();
}

void Database::clearAll() {
    pqxx::work tx(connection_);
    tx.exec("DELETE FROM students");
    tx.commit();
}
