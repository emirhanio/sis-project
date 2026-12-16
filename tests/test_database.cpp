// Integration tests for the database layer. They need a running PostgreSQL
// and the DB_* environment variables (scripts/test.sh provides both).
// Every test starts with an empty students table.
#include <cstdlib>
#include <memory>

#include <gtest/gtest.h>
#include <pqxx/pqxx>

#include "database.h"

namespace {

class DatabaseTest : public ::testing::Test {
protected:
    void SetUp() override {
        if (std::getenv("DB_HOST") == nullptr) {
            GTEST_SKIP() << "DB_HOST is not set, skipping integration tests.";
        }
        db = std::make_unique<Database>(Database::fromEnvironment());
        db->ensureSchema();
        db->clearAll();
    }

    std::unique_ptr<Database> db;
    const Student ali{1001, "Ali", "Yilmaz", "CSE", "ali@school.edu"};
    const Student ayse{1002, "Ayse", "Kaya", "EE", "ayse@school.edu"};
};

}  // namespace

TEST_F(DatabaseTest, AddThenListReturnsStudent) {
    db->addStudent(ali);

    const auto students = db->listStudents();
    ASSERT_EQ(students.size(), 1u);
    EXPECT_EQ(students[0].id, 1001);
    EXPECT_EQ(students[0].name, "Ali");
    EXPECT_EQ(students[0].email, "ali@school.edu");
}

TEST_F(DatabaseTest, ListIsSortedById) {
    db->addStudent(ayse);
    db->addStudent(ali);

    const auto students = db->listStudents();
    ASSERT_EQ(students.size(), 2u);
    EXPECT_EQ(students[0].id, 1001);
    EXPECT_EQ(students[1].id, 1002);
}

TEST_F(DatabaseTest, DuplicateIdIsRejected) {
    db->addStudent(ali);
    Student copy = ayse;
    copy.id = ali.id;
    EXPECT_THROW(db->addStudent(copy), pqxx::unique_violation);
}

TEST_F(DatabaseTest, UpdateChangesOnlyGivenFields) {
    db->addStudent(ali);
    StudentUpdate update;
    update.email = "ali.yilmaz@school.edu";
    db->updateStudent(ali.id, update);

    const auto students = db->listStudents();
    ASSERT_EQ(students.size(), 1u);
    EXPECT_EQ(students[0].email, "ali.yilmaz@school.edu");
    EXPECT_EQ(students[0].name, "Ali");
    EXPECT_EQ(students[0].department, "CSE");
}

TEST_F(DatabaseTest, UpdateMissingStudentThrowsNotFound) {
    StudentUpdate update;
    update.name = "Nobody";
    EXPECT_THROW(db->updateStudent(9999, update), NotFoundError);
}

TEST_F(DatabaseTest, FailedUpdateIsRolledBack) {
    db->addStudent(ali);
    db->addStudent(ayse);

    // Changing Ali's name and email in one update; the email is taken,
    // so the whole transaction must roll back and the name must not change.
    StudentUpdate update;
    update.name = "Changed";
    update.email = ayse.email;
    EXPECT_THROW(db->updateStudent(ali.id, update), pqxx::unique_violation);

    const auto students = db->listStudents();
    EXPECT_EQ(students[0].name, "Ali");
    EXPECT_EQ(students[0].email, "ali@school.edu");
}

TEST_F(DatabaseTest, DeleteRemovesStudent) {
    db->addStudent(ali);
    db->addStudent(ayse);
    db->deleteStudent(ali.id);

    const auto students = db->listStudents();
    ASSERT_EQ(students.size(), 1u);
    EXPECT_EQ(students[0].id, 1002);
}

TEST_F(DatabaseTest, DeleteMissingStudentThrowsNotFound) {
    EXPECT_THROW(db->deleteStudent(9999), NotFoundError);
}
