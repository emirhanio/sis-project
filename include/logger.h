#pragma once

#include <string>

// Appends timestamped lines to a log file.
// The file path comes from the SIS_LOG_FILE environment variable.
// If it is not set, logging is turned off.
namespace logger {

void info(const std::string& message);
void error(const std::string& message);

}  // namespace logger
