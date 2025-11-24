/*
 * HAML Display v2 - Main Program
 *
 * Generated from ShimSpec → Modular architecture
 * - Init code: Generated from specs/ssd1306-shimspec.json
 * - Frame handler: Custom JSON parsing in haml_frame_handler.c
 * - Platform I2C: Linux ioctl in platform_i2c.c
 */

#include "haml_display.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_JSON_SIZE 65536

/* External cleanup function */
extern void haml_i2c_cleanup(void);

/* Print usage */
void print_usage(const char *progname) {
    printf("HAML Display v2 - Hardware Abstraction via Machine Learning\n\n");
    printf("Usage:\n");
    printf("  %s <json-file>        Execute commands from JSON file\n", progname);
    printf("  %s -                  Read JSON from stdin\n", progname);
    printf("  %s --help             Show this help\n\n", progname);
    printf("Architecture:\n");
    printf("  - Init: Generated from ShimSpec JSON\n");
    printf("  - Frame: Custom JSON parser\n");
    printf("  - Platform: Linux I2C ioctl\n");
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

    // Execute command
    int result = haml_display_apply_frame(json_buffer);

    // Cleanup
    haml_i2c_cleanup();
    free(json_buffer);

    return result;
}
