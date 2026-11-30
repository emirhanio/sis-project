// Student Information System - CLI entry point (Week 1 skeleton)
#include <iostream>
#include <string>

namespace {

void printUsage() {
    std::cout << "Usage: sis <command> [options]\n\n"
                 "Commands:\n"
                 "  add     --id <id> --name <name> --surname <surname> --dept <dept> --email <email>\n"
                 "  list\n"
                 "  update  --id <id> [--name ..] [--surname ..] [--dept ..] [--email ..]\n"
                 "  delete  --id <id>\n";
}

}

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

    if (command == "add" || command == "list" ||
        command == "update" || command == "delete") {
        std::cout << "'" << command << "' is not implemented yet.\n";
        return 0;
    }

    std::cerr << "Unknown command: " << command << "\n\n";
    printUsage();
    return 1;
}
