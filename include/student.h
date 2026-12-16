#pragma once

#include <string>

// One row of the students table.
struct Student {
    int id = 0;
    std::string name;
    std::string surname;
    std::string department;
    std::string email;
};
