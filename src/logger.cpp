#include "logger.h"

#include <cstdlib>
#include <ctime>
#include <fstream>

namespace {

std::string timestamp() {
    const std::time_t now = std::time(nullptr);
    char buffer[32];
    std::strftime(buffer, sizeof(buffer), "%Y-%m-%d %H:%M:%S", std::localtime(&now));
    return buffer;
}

void write(const std::string& level, const std::string& message) {
    const char* path = std::getenv("SIS_LOG_FILE");
    if (path == nullptr || *path == '\0') {
        return;
    }
    std::ofstream file(path, std::ios::app);
    if (file) {
        file << timestamp() << " [" << level << "] " << message << '\n';
    }
}

}  // namespace

namespace logger {

void info(const std::string& message) { write("INFO", message); }
void error(const std::string& message) { write("ERROR", message); }

}  // namespace logger
