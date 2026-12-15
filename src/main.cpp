// Student Information System - command-line interface.
#include <cstdio>
#include <iostream>
#include <map>
#include <string>
#include <vector>

#include <pqxx/pqxx>

#include "database.h"
#include "logger.h"
#include "validation.h"

namespace {

using Options = std::map<std::string, std::string>;

void printUsage() {
    std::cout << "Usage: sis <command> [options]\n\n"
                 "Commands:\n"
                 "  add     --id <id> --name <name> --surname <surname> --dept <dept> --email <email>\n"
                 "  list\n"
                 "  update  --id <id> [--name ..] [--surname ..] [--dept ..] [--email ..]\n"
                 "  delete  --id <id>\n";
}

// Turns "--id 1001 --name Ali" into {"id": "1001", "name": "Ali"}.
Options parseOptions(int argc, char* argv[], int first) {
    Options options;
    for (int i = first; i < argc; i += 2) {
        const std::string key = argv[i];
        if (key.rfind("--", 0) != 0 || key.size() < 3) {
            throw ValidationError("Expected an option like --id, got '" + key + "'.");
        }
        if (i + 1 >= argc) {
            throw ValidationError("Missing value for " + key + ".");
        }
        options[key.substr(2)] = argv[i + 1];
    }
    return options;
}

std::string require(const Options& options, const std::string& key) {
    const auto it = options.find(key);
    if (it == options.end()) {
        throw ValidationError("Missing required option --" + key + ".");
    }
    return it->second;
}

void rejectUnknown(const Options& options, const std::vector<std::string>& allowed) {
    for (const auto& [key, value] : options) {
        bool known = false;
        for (const auto& name : allowed) {
            known = known || key == name;
        }
        if (!known) {
            throw ValidationError("Unknown option --" + key + ".");
        }
    }
}

int runAdd(Database& db, const Options& options) {
    rejectUnknown(options, {"id", "name", "surname", "dept", "email"});
    Student s;
    s.id = parseId(require(options, "id"));
    s.name = require(options, "name");
    s.surname = require(options, "surname");
    s.department = require(options, "dept");
    s.email = require(options, "email");
    validateStudent(s);

    db.addStudent(s);
    logger::info("add id=" + std::to_string(s.id));
    std::cout << "Student " << s.id << " added.\n";
    return 0;
}

int runList(Database& db, const Options& options) {
    rejectUnknown(options, {});
    const std::vector<Student> students = db.listStudents();
    logger::info("list count=" + std::to_string(students.size()));
    if (students.empty()) {
        std::cout << "No students found.\n";
        return 0;
    }
    std::printf("%-8s %-15s %-15s %-8s %s\n", "ID", "NAME", "SURNAME", "DEPT", "EMAIL");
    for (const Student& s : students) {
        std::printf("%-8d %-15s %-15s %-8s %s\n", s.id, s.name.c_str(), s.surname.c_str(),
                    s.department.c_str(), s.email.c_str());
    }
    return 0;
}

int runUpdate(Database& db, const Options& options) {
    rejectUnknown(options, {"id", "name", "surname", "dept", "email"});
    const int id = parseId(require(options, "id"));
    StudentUpdate update;
    if (options.count("name")) {
        validateName(options.at("name"), "Name");
        update.name = options.at("name");
    }
    if (options.count("surname")) {
        validateName(options.at("surname"), "Surname");
        update.surname = options.at("surname");
    }
    if (options.count("dept")) {
        validateDepartment(options.at("dept"));
        update.department = options.at("dept");
    }
    if (options.count("email")) {
        validateEmail(options.at("email"));
        update.email = options.at("email");
    }
    if (!update.name && !update.surname && !update.department && !update.email) {
        throw ValidationError("Nothing to update. Give at least one of --name, --surname, --dept, --email.");
    }

    db.updateStudent(id, update);
    logger::info("update id=" + std::to_string(id));
    std::cout << "Student " << id << " updated.\n";
    return 0;
}

int runDelete(Database& db, const Options& options) {
    rejectUnknown(options, {"id"});
    const int id = parseId(require(options, "id"));
    db.deleteStudent(id);
    logger::info("delete id=" + std::to_string(id));
    std::cout << "Student " << id << " deleted.\n";
    return 0;
}

// Prints the message for the user and writes it to the log.
int fail(const std::string& message) {
    std::cerr << "Error: " << message << '\n';
    logger::error(message);
    return 1;
}

}  // namespace

int main(int argc, char* argv[]) {
    if (argc < 2) {
        printUsage();
        return 1;
    }
    const std::string command = argv[1];
    if (command == "--help" || command == "-h") {
        printUsage();
        return 0;
    }
    if (command != "add" && command != "list" && command != "update" && command != "delete") {
        std::cerr << "Unknown command: " << command << "\n\n";
        printUsage();
        return 1;
    }

    try {
        const Options options = parseOptions(argc, argv, 2);
        Database db = Database::fromEnvironment();
        db.ensureSchema();

        if (command == "add") {
            return runAdd(db, options);
        }
        if (command == "list") {
            return runList(db, options);
        }
        if (command == "update") {
            return runUpdate(db, options);
        }
        return runDelete(db, options);
    } catch (const ValidationError& e) {
        return fail(e.what());
    } catch (const NotFoundError& e) {
        return fail(e.what());
    } catch (const pqxx::unique_violation&) {
        return fail("A student with this ID or email already exists.");
    } catch (const pqxx::broken_connection& e) {
        return fail(std::string("Cannot connect to the database: ") + e.what());
    } catch (const std::exception& e) {
        return fail(e.what());
    }
}
