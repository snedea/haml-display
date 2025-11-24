CC = gcc
CFLAGS = -Wall -Wextra -O2 -std=c99 -I$(GEN_DIR)
LDFLAGS =
TARGET = haml-display
SRC_DIR = src
BUILD_DIR = build
GEN_DIR = $(BUILD_DIR)/gen
SPECS_DIR = specs
TOOLS_DIR = tools

# Source files
MAIN_SRC = $(SRC_DIR)/main.c
PLATFORM_SRC = $(SRC_DIR)/platform_i2c.c
HANDLER_SRC = $(SRC_DIR)/haml_frame_handler.c
GENERATED_SRC = $(GEN_DIR)/haml-display.c

# Object files
OBJECTS = $(BUILD_DIR)/main.o \
          $(BUILD_DIR)/platform_i2c.o \
          $(BUILD_DIR)/haml_frame_handler.o \
          $(BUILD_DIR)/haml-display-gen.o

# Binaries
BINARY = $(BUILD_DIR)/$(TARGET)
CODEGEN = $(TOOLS_DIR)/haml_codegen.py
SHIMSPEC = $(SPECS_DIR)/ssd1306-shimspec.json

.PHONY: all clean install test help codegen

all: $(BINARY)

# Run codegen to generate init code and header
codegen: $(GEN_DIR)/haml-display.c

$(GEN_DIR)/haml-display.c: $(SHIMSPEC) $(CODEGEN)
	@echo "🔧 Generating code from ShimSpec..."
	@mkdir -p $(GEN_DIR)
	python3 $(CODEGEN) $(SHIMSPEC) $(GEN_DIR)

# Create build directory
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Compile main
$(BUILD_DIR)/main.o: $(MAIN_SRC) $(GEN_DIR)/haml_display.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile platform I2C layer
$(BUILD_DIR)/platform_i2c.o: $(PLATFORM_SRC) $(GEN_DIR)/haml_display.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile frame handler
$(BUILD_DIR)/haml_frame_handler.o: $(HANDLER_SRC) $(GEN_DIR)/haml_display.h | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile generated init code
$(BUILD_DIR)/haml-display-gen.o: $(GENERATED_SRC) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Link everything together
$(BINARY): codegen $(OBJECTS)
	@echo "🔗 Linking HAML Display v2..."
	$(CC) $(CFLAGS) -o $@ $(OBJECTS) $(LDFLAGS)
	@echo "✅ Build complete: $(BINARY)"

clean:
	rm -rf $(BUILD_DIR)
	@echo "🧹 Cleaned build artifacts"

install: $(BINARY)
	install -m 755 $(BINARY) /usr/local/bin/$(TARGET)
	@echo "📦 Installed to /usr/local/bin/$(TARGET)"

test: $(BINARY)
	@echo "🧪 Testing HAML Display v2..."
	@echo "Running: $(BINARY) test/test-clear.json"
	@$(BINARY) test/test-clear.json

help:
	@echo "HAML Display v2 Build System"
	@echo "Architecture: ShimSpec → Codegen → Modular C"
	@echo ""
	@echo "Targets:"
	@echo "  all      - Generate code and build (default)"
	@echo "  codegen  - Run codegen from ShimSpec"
	@echo "  clean    - Remove build artifacts"
	@echo "  install  - Install to /usr/local/bin"
	@echo "  test     - Run test command"
	@echo "  help     - Show this message"
	@echo ""
	@echo "Files:"
	@echo "  ShimSpec: $(SHIMSPEC)"
	@echo "  Codegen:  $(CODEGEN)"
	@echo "  Output:   $(BINARY)"
