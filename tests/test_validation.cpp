// Unit tests for input validation. They do not need a database.
#include <gtest/gtest.h>

#include "validation.h"

TEST(ParseId, AcceptsPositiveNumber) {
    EXPECT_EQ(parseId("1001"), 1001);
}

TEST(ParseId, RejectsLettersAndSigns) {
    EXPECT_THROW(parseId("abc"), ValidationError);
    EXPECT_THROW(parseId("12a"), ValidationError);
    EXPECT_THROW(parseId("-5"), ValidationError);
}

TEST(ParseId, RejectsEmptyZeroAndTooLong) {
    EXPECT_THROW(parseId(""), ValidationError);
    EXPECT_THROW(parseId("0"), ValidationError);
    EXPECT_THROW(parseId("1234567890"), ValidationError);
}

TEST(ValidateEmail, AcceptsValidAddresses) {
    EXPECT_NO_THROW(validateEmail("ali@school.edu"));
    EXPECT_NO_THROW(validateEmail("ali.yilmaz+cse@stu.fbu.edu.tr"));
}

TEST(ValidateEmail, RejectsInvalidAddresses) {
    EXPECT_THROW(validateEmail(""), ValidationError);
    EXPECT_THROW(validateEmail("ali"), ValidationError);
    EXPECT_THROW(validateEmail("ali@school"), ValidationError);
    EXPECT_THROW(validateEmail("ali school@edu.com"), ValidationError);
}

TEST(ValidateName, RejectsEmptyDigitsAndTooLong) {
    EXPECT_THROW(validateName("", "Name"), ValidationError);
    EXPECT_THROW(validateName("   ", "Name"), ValidationError);
    EXPECT_THROW(validateName("Ali2", "Name"), ValidationError);
    EXPECT_THROW(validateName(std::string(51, 'a'), "Name"), ValidationError);
    EXPECT_NO_THROW(validateName("Ayşe", "Name"));
}

TEST(ValidateDepartment, RejectsBlank) {
    EXPECT_THROW(validateDepartment(" "), ValidationError);
    EXPECT_NO_THROW(validateDepartment("CSE"));
}

TEST(ValidateStudent, AcceptsCompleteStudentAndRejectsBadField) {
    Student s{1001, "Ali", "Yilmaz", "CSE", "ali@school.edu"};
    EXPECT_NO_THROW(validateStudent(s));

    s.email = "not-an-email";
    EXPECT_THROW(validateStudent(s), ValidationError);
}
