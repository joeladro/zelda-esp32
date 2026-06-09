#include "unity.h"

void setUp(void) {}
void tearDown(void) {}

void test_framework_works(void) {
    TEST_ASSERT_EQUAL(1, 1);
}

void test_addition(void) {
    TEST_ASSERT_EQUAL(4, 2 + 2);
}

int main(void) {
    UNITY_BEGIN();
    RUN_TEST(test_framework_works);
    RUN_TEST(test_addition);
    return UNITY_END();
}
