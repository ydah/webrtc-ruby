CC = cc
CFLAGS = -Wall -Wextra -fPIC -O2 -DWEBRTC_RUBY_BUILDING
LDFLAGS = -shared

UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
	TARGET = libwebrtc_ruby.dylib
	LDFLAGS += -dynamiclib -install_name @rpath/$(TARGET)
else ifeq ($(OS),Windows_NT)
	TARGET = webrtc_ruby.dll
else
	TARGET = libwebrtc_ruby.so
endif

SOURCES = webrtc_ruby.c
OBJECTS = $(SOURCES:.c=.o)

BUILD_DIR = build

all: $(BUILD_DIR)/$(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/$(TARGET): $(SOURCES) | $(BUILD_DIR)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SOURCES)

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all clean
