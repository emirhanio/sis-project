#pragma once

#include <optional>
#include <stdexcept>
#include <string>
#include <vector>

#include <pqxx/pqxx>

#include "student.h"

// Thrown when a student with the given ID does not exist.
class NotFoundError : public std::runtime_error {
public:
    using std::runtime_error::runtime_error;
};

// Fields to change in an update. Empty optionals are left unchanged.
struct StudentUpdate {
    std::optional<std::string> name;
    std::optional<std::string> surname;
    std::optional<std::string> department;
    std::optional<std::string> email;
};

class Database {
public:
    // Connects using DB_HOST, DB_PORT, DB_NAME, DB_USER and DB_PASSWORD.
    static Database fromEnvironment();

    explicit Database(const std::string& connectionString);

    // Creates the students table if it does not exist yet.
    void ensureSchema();

    void addStudent(const Student& student);
    std::vector<Student> listStudents();
    void updateStudent(int id, const StudentUpdate& update);
    void deleteStudent(int id);

    // Deletes every student. Used by the integration tests.
    void clearAll();


private:
    pqxx::connection connection_;
};
