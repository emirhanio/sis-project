#include "validation.h"

#include <cctype>
#include <regex>

namespace {

constexpr std::size_t kMaxNameLength = 50;
constexpr std::size_t kMaxDepartmentLength = 50;
constexpr std::size_t kMaxEmailLength = 100;

bool isBlank(const std::string& value) {
    for (unsigned char c : value) {
        if (!std::isspace(c)) {
            return false;
        }
    }
    return true;
}

}  // namespace

int parseId(const std::string& text) {
    if (text.empty() || text.size() > 9) {
        throw ValidationError("ID must be a positive number with at most 9 digits.");
    }
    for (unsigned char c : text) {
        if (!std::isdigit(c)) {
            throw ValidationError("ID must contain only digits: '" + text + "'.");
        }
    }
    const int id = std::stoi(text);
    if (id <= 0) {
        throw ValidationError("ID must be greater than zero.");
    }
    return id;
}

void validateName(const std::string& value, const std::string& field) {
    if (isBlank(value)) {
        throw ValidationError(field + " must not be empty.");
    }
    if (value.size() > kMaxNameLength) {
        throw ValidationError(field + " must be at most 50 characters.");
    }
    for (unsigned char c : value) {
        if (std::isdigit(c)) {
            throw ValidationError(field + " must not contain digits.");
        }
    }
}

void validateDepartment(const std::string& value) {
    if (isBlank(value)) {
        throw ValidationError("Department must not be empty.");
    }
    if (value.size() > kMaxDepartmentLength) {
        throw ValidationError("Department must be at most 50 characters.");
    }
}

void validateEmail(const std::string& value) {
    static const std::regex pattern(R"(^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$)");
    if (value.size() > kMaxEmailLength || !std::regex_match(value, pattern)) {
        throw ValidationError("Invalid email address: '" + value + "'.");
    }
}

void validateStudent(const Student& student) {
    if (student.id <= 0) {
        throw ValidationError("ID must be greater than zero.");
    }
    validateName(student.name, "Name");
    validateName(student.surname, "Surname");
    validateDepartment(student.department);
    validateEmail(student.email);
}
