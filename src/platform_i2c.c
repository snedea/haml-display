/*
 * Platform I2C Layer for HAML Display
 *
 * Provides low-level I2C communication using Linux ioctl
 * This is the only platform-specific code in the system.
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

#define I2C_DEVICE "/dev/i2c-1"

/* Global I2C file descriptor (initialized on first write) */
static int i2c_fd = -1;
static uint8_t current_addr = 0;

/* Initialize I2C device if needed */
static int ensure_i2c_open(uint8_t addr) {
    if (i2c_fd >= 0 && current_addr == addr) {
        return 0; // Already open for this address
    }

    if (i2c_fd >= 0) {
        close(i2c_fd);
    }

    i2c_fd = open(I2C_DEVICE, O_RDWR);
    if (i2c_fd < 0) {
        perror("Failed to open I2C device");
        return -1;
    }

    if (ioctl(i2c_fd, I2C_SLAVE, addr) < 0) {
        perror("Failed to set I2C address");
        close(i2c_fd);
        i2c_fd = -1;
        return -1;
    }

    current_addr = addr;
    return 0;
}

/* Write raw bytes to I2C - Interface required by generated code */
void haml_i2c_write(uint8_t addr, const uint8_t *data, uint16_t len) {
    if (ensure_i2c_open(addr) < 0) {
        fprintf(stderr, "Failed to open I2C for address 0x%02X\n", addr);
        return;
    }

    ssize_t result = write(i2c_fd, data, len);
    if (result != (ssize_t)len) {
        fprintf(stderr, "I2C write failed: %s (wrote %zd of %u bytes)\n",
                strerror(errno), result, len);
    }
}

/* Cleanup function (call at program exit) */
void haml_i2c_cleanup(void) {
    if (i2c_fd >= 0) {
        close(i2c_fd);
        i2c_fd = -1;
    }
}
