/*
 * HAML Display Bridge - Hardware Abstraction via Machine Learning
 *
 * Direct AI-to-Hardware translation system
 * Takes JSON from LLM and executes raw I2C register commands
 * NO abstraction libraries - only standard C and Linux I2C ioctl
 *
 * This program proves that software layers can be replaced by AI intelligence.
 */

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <linux/i2c-dev.h>
#include <errno.h>
#include <ctype.h>

#define I2C_DEVICE "/dev/i2c-1"
#define SSD1306_ADDR 0x3C
#define MAX_I2C_BUFFER 256
#define MAX_JSON_SIZE 65536

/* Color codes for output */
#define COLOR_RESET   "\033[0m"
#define COLOR_GREEN   "\033[32m"
#define COLOR_YELLOW  "\033[33m"
#define COLOR_BLUE    "\033[34m"
#define COLOR_MAGENTA "\033[35m"
#define COLOR_CYAN    "\033[36m"
#define COLOR_RED     "\033[31m"

typedef struct {
    int fd;
    uint8_t addr;
} i2c_device_t;

/* Open I2C device */
int i2c_open(i2c_device_t *dev, const char *device, uint8_t addr) {
    dev->fd = open(device, O_RDWR);
    if (dev->fd < 0) {
        perror("Failed to open I2C device");
        return -1;
    }

    if (ioctl(dev->fd, I2C_SLAVE, addr) < 0) {
        perror("Failed to set I2C address");
        close(dev->fd);
        return -1;
    }

    dev->addr = addr;
    return 0;
}

/* Close I2C device */
void i2c_close(i2c_device_t *dev) {
    if (dev->fd >= 0) {
        close(dev->fd);
        dev->fd = -1;
    }
}

/* Write raw bytes to I2C */
int i2c_write_raw(i2c_device_t *dev, uint8_t *data, size_t len) {
    ssize_t result = write(dev->fd, data, len);
    if (result != (ssize_t)len) {
        fprintf(stderr, "I2C write failed: %s (wrote %zd of %zu bytes)\n",
                strerror(errno), result, len);
        return -1;
    }
    return 0;
}

/* Parse hex string to byte */
int parse_hex_byte(const char *str, uint8_t *out) {
    if (strncmp(str, "0x", 2) == 0 || strncmp(str, "0X", 2) == 0) {
        str += 2;
    }

    char *endptr;
    long val = strtol(str, &endptr, 16);

    if (endptr == str || val < 0 || val > 0xFF) {
        return -1;
    }

    *out = (uint8_t)val;
    return 0;
}

/* Find JSON value after a key */
char* find_json_value(const char *json, const char *key) {
    char search[256];
    snprintf(search, sizeof(search), "\"%s\"", key);

    char *pos = strstr(json, search);
    if (!pos) return NULL;

    pos += strlen(search);
    while (*pos && (*pos == ' ' || *pos == ':' || *pos == '\t' || *pos == '\n')) {
        pos++;
    }

    return pos;
}

/* Extract string value from JSON */
int extract_json_string(const char *json_value, char *out, size_t out_size) {
    if (*json_value != '"') return -1;

    json_value++; // Skip opening quote
    size_t i = 0;

    while (*json_value && *json_value != '"' && i < out_size - 1) {
        out[i++] = *json_value++;
    }

    out[i] = '\0';
    return (*json_value == '"') ? 0 : -1;
}

/* Process FILL directive: FILL:0xVV:NNN */
int process_fill(i2c_device_t *dev, const char *fill_spec, uint8_t control_byte) {
    uint8_t fill_value;
    int count;

    if (sscanf(fill_spec, "FILL:0x%hhx:%d", &fill_value, &count) != 2 &&
        sscanf(fill_spec, "FILL:%hhx:%d", &fill_value, &count) != 2) {
        fprintf(stderr, "Invalid FILL format: %s\n", fill_spec);
        return -1;
    }

    if (count <= 0 || count > 65536) {
        fprintf(stderr, "Invalid FILL count: %d\n", count);
        return -1;
    }

    printf("      " COLOR_CYAN "FILL" COLOR_RESET ": Writing 0x%02X × %d bytes\n",
           fill_value, count);

    uint8_t buffer[129]; // Control byte + 128 data bytes
    buffer[0] = control_byte;
    memset(&buffer[1], fill_value, 128);

    int remaining = count;
    while (remaining > 0) {
        int chunk = (remaining > 128) ? 128 : remaining;
        if (i2c_write_raw(dev, buffer, chunk + 1) < 0) {
            return -1;
        }
        remaining -= chunk;
    }

    return 0;
}

/* Process one I2C sequence entry */
int process_i2c_entry(i2c_device_t *dev, const char *entry_start, const char *entry_end) {
    // Find control byte
    char *control_pos = strstr(entry_start, "\"control\"");
    if (!control_pos || control_pos > entry_end) {
        fprintf(stderr, "No control byte found in entry\n");
        return -1;
    }

    control_pos = strchr(control_pos, ':');
    if (!control_pos) return -1;

    while (*control_pos && !isalnum(*control_pos)) control_pos++;

    uint8_t control_byte;
    if (parse_hex_byte(control_pos, &control_byte) < 0) {
        fprintf(stderr, "Invalid control byte\n");
        return -1;
    }

    // Find description
    char description[256] = "";
    char *desc_pos = strstr(entry_start, "\"description\"");
    if (desc_pos && desc_pos < entry_end) {
        desc_pos = strchr(desc_pos, ':');
        if (desc_pos) {
            while (*desc_pos && !isalnum(*desc_pos) && *desc_pos != '"') desc_pos++;
            if (*desc_pos == '"') {
                extract_json_string(desc_pos, description, sizeof(description));
            }
        }
    }

    printf("    " COLOR_MAGENTA "→" COLOR_RESET " Control: " COLOR_YELLOW "0x%02X" COLOR_RESET,
           control_byte);
    if (description[0]) {
        printf(" (%s)", description);
    }
    printf("\n");

    // Find data array
    char *data_pos = strstr(entry_start, "\"data\"");
    if (!data_pos || data_pos > entry_end) {
        fprintf(stderr, "No data array found in entry\n");
        return -1;
    }

    data_pos = strchr(data_pos, '[');
    if (!data_pos) {
        fprintf(stderr, "No data array opening bracket\n");
        return -1;
    }
    data_pos++;

    char *data_end = strchr(data_pos, ']');
    if (!data_end || data_end > entry_end) {
        fprintf(stderr, "No data array closing bracket\n");
        return -1;
    }

    // Parse data values
    uint8_t buffer[MAX_I2C_BUFFER];
    buffer[0] = control_byte;
    int data_count = 1;

    char *current = data_pos;
    while (current < data_end && data_count < MAX_I2C_BUFFER) {
        while (*current && (*current == ' ' || *current == ',' || *current == '"' ||
               *current == '\t' || *current == '\n')) {
            current++;
        }

        if (current >= data_end) break;

        // Check for FILL directive
        if (strncmp(current, "FILL:", 5) == 0) {
            char fill_spec[64];
            int i = 0;
            while (current < data_end && *current != '"' && *current != ',' &&
                   i < (int)sizeof(fill_spec) - 1) {
                fill_spec[i++] = *current++;
            }
            fill_spec[i] = '\0';

            return process_fill(dev, fill_spec, control_byte);
        }

        // Parse hex byte
        uint8_t byte_val;
        if (parse_hex_byte(current, &byte_val) < 0) {
            fprintf(stderr, "Invalid hex value at: %.20s\n", current);
            return -1;
        }

        buffer[data_count++] = byte_val;

        // Skip to next value
        while (*current && *current != ',' && *current != ']') {
            current++;
        }
    }

    // Write to I2C
    if (data_count > 1) {
        printf("      " COLOR_BLUE "Writing" COLOR_RESET ": ");
        for (int i = 1; i < data_count && i < 20; i++) {
            printf("0x%02X ", buffer[i]);
        }
        if (data_count > 20) printf("... (%d bytes)", data_count - 1);
        printf("\n");

        if (i2c_write_raw(dev, buffer, data_count) < 0) {
            return -1;
        }
    }

    return 0;
}

/* Parse and execute JSON command */
int execute_json_command(i2c_device_t *dev, const char *json) {
    printf("\n" COLOR_CYAN "═══ Processing LLM Command ═══" COLOR_RESET "\n");

    // Extract command
    char *cmd_pos = find_json_value(json, "command");
    if (cmd_pos) {
        char command[256];
        if (extract_json_string(cmd_pos, command, sizeof(command)) == 0) {
            printf(COLOR_GREEN "Command:" COLOR_RESET " \"%s\"\n", command);
        }
    }

    // Extract description
    char *desc_pos = find_json_value(json, "description");
    if (desc_pos) {
        char description[512];
        if (extract_json_string(desc_pos, description, sizeof(description)) == 0) {
            printf(COLOR_GREEN "Action:" COLOR_RESET " %s\n", description);
        }
    }

    // Find i2c_sequence array
    char *seq_pos = strstr(json, "\"i2c_sequence\"");
    if (!seq_pos) {
        fprintf(stderr, "No i2c_sequence found in JSON\n");
        return -1;
    }

    seq_pos = strchr(seq_pos, '[');
    if (!seq_pos) {
        fprintf(stderr, "No i2c_sequence array found\n");
        return -1;
    }
    seq_pos++;

    char *seq_end = strchr(seq_pos, ']');
    if (!seq_end) {
        fprintf(stderr, "No i2c_sequence array end found\n");
        return -1;
    }

    printf("\n" COLOR_YELLOW "Executing I2C sequence..." COLOR_RESET "\n");

    // Parse each entry in sequence
    int entry_num = 1;
    char *current = seq_pos;

    while (current < seq_end) {
        // Find next object
        while (*current && *current != '{') current++;
        if (current >= seq_end) break;

        char *entry_start = current;
        int brace_count = 0;

        // Find matching closing brace
        do {
            if (*current == '{') brace_count++;
            if (*current == '}') brace_count--;
            current++;
        } while (brace_count > 0 && current < seq_end);

        char *entry_end = current;

        printf("  " COLOR_CYAN "Entry %d:" COLOR_RESET "\n", entry_num++);

        if (process_i2c_entry(dev, entry_start, entry_end) < 0) {
            fprintf(stderr, COLOR_RED "Failed to process entry\n" COLOR_RESET);
            return -1;
        }
    }

    printf("\n" COLOR_GREEN "✓ Command executed successfully" COLOR_RESET "\n\n");
    return 0;
}

/* Print usage */
void print_usage(const char *progname) {
    printf("HAML Display Bridge - Hardware Abstraction via Machine Learning\n\n");
    printf("Usage:\n");
    printf("  %s <json-file>        Execute commands from JSON file\n", progname);
    printf("  %s -                  Read JSON from stdin\n", progname);
    printf("  %s --help             Show this help\n\n", progname);
    printf("This program translates LLM output directly to SSD1306 I2C commands.\n");
    printf("No abstraction libraries. Pure AI-to-hardware translation.\n");
}

int main(int argc, char *argv[]) {
    if (argc < 2 || strcmp(argv[1], "--help") == 0) {
        print_usage(argv[0]);
        return (argc < 2) ? 1 : 0;
    }

    // Read JSON input
    char *json_buffer = malloc(MAX_JSON_SIZE);
    if (!json_buffer) {
        perror("malloc");
        return 1;
    }

    size_t json_len = 0;

    if (strcmp(argv[1], "-") == 0) {
        // Read from stdin
        json_len = fread(json_buffer, 1, MAX_JSON_SIZE - 1, stdin);
    } else {
        // Read from file
        FILE *fp = fopen(argv[1], "r");
        if (!fp) {
            perror("fopen");
            free(json_buffer);
            return 1;
        }
        json_len = fread(json_buffer, 1, MAX_JSON_SIZE - 1, fp);
        fclose(fp);
    }

    json_buffer[json_len] = '\0';

    if (json_len == 0) {
        fprintf(stderr, "No input data\n");
        free(json_buffer);
        return 1;
    }

    // Open I2C device
    i2c_device_t dev;
    if (i2c_open(&dev, I2C_DEVICE, SSD1306_ADDR) < 0) {
        free(json_buffer);
        return 1;
    }

    printf(COLOR_CYAN "HAML Display Bridge" COLOR_RESET "\n");
    printf("Device: %s @ 0x%02X\n", I2C_DEVICE, SSD1306_ADDR);

    // Execute command
    int result = execute_json_command(&dev, json_buffer);

    // Cleanup
    i2c_close(&dev);
    free(json_buffer);

    return result;
}
