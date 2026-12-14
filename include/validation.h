#pragma once

#include <optional>
#include <stdexcept>
#include <string>

#include "student.h"

// Thrown when user input is not valid. The message is shown to the user.
class ValidationError : public std::invalid_argument {
public:
    using std::invalid_argument::invalid_argument;
};

// Each function throws ValidationError with a clear message on bad input.
int parseId(const std::string& text);
void validateName(const std::string& value, const std::string& field);
void validateDepartment(const std::string& value);
void validateEmail(const std::string& value);

// Validates every field of a new student.
void validateStudent(const Student& student);
