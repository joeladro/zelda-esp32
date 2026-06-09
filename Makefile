CXX = g++
CXXFLAGS = -std=c++11 -Wall -Wextra -I src -I test/unity
CC = gcc
CFLAGS = -Wall -Wextra -I test/unity

BUILD_DIR = test/build

UNITY_OBJ = $(BUILD_DIR)/unity.o
TEST_OBJ = $(BUILD_DIR)/test_main.o
TARGET = tests

.PHONY: all test clean

all: test

test: $(TARGET)
	./$(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(UNITY_OBJ): test/unity/unity.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(TEST_OBJ): test/test_main.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(TARGET): $(TEST_OBJ) $(UNITY_OBJ)
	$(CXX) $^ -o $@

clean:
	rm -rf $(BUILD_DIR) $(TARGET)
