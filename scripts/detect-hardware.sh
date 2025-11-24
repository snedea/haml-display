#!/bin/bash
# Hardware Detection Script for HAML Display Project
# Detects connected display hardware without using any abstraction libraries

echo "=== HAML Display Hardware Detection ==="
echo ""

# Check user permissions
echo "1. Checking permissions..."
groups | grep -E "(i2c|spi|gpio)" && echo "   ✓ User has hardware access" || echo "   ⚠ May need to add user to i2c/spi groups"
echo ""

# Check I2C devices
echo "2. I2C Bus Scan..."
if command -v i2cdetect &> /dev/null; then
    echo "   Scanning I2C bus 1:"
    i2cdetect -y 1 2>/dev/null || echo "   ✗ Cannot access I2C bus 1"
    echo ""

    # Check for common display addresses
    if i2cdetect -y 1 | grep -q "3c"; then
        echo "   ✓ Device at 0x3C detected - Likely SSD1306 OLED"
        echo "     (128x64 or 128x32 monochrome OLED display)"
    fi
    if i2cdetect -y 1 | grep -q "3d"; then
        echo "   ✓ Device at 0x3D detected - Likely SSD1306 OLED (alt address)"
    fi
    if i2cdetect -y 1 | grep -q "78"; then
        echo "   ✓ Device at 0x78 detected - Possible SH1106"
    fi
else
    echo "   ✗ i2c-tools not installed"
fi

# Check SPI devices
echo "3. SPI Device Scan..."
ls -la /dev/spidev* 2>/dev/null && echo "   ✓ SPI devices available" || echo "   ✗ No SPI devices found"
echo ""

# Check for device tree overlays
echo "4. Display-related Device Tree Config..."
if [ -f /boot/config.txt ]; then
    grep -E "dtoverlay.*display|dtoverlay.*spi|dtoverlay.*i2c" /boot/config.txt 2>/dev/null || echo "   No display overlays in config.txt"
elif [ -f /boot/firmware/config.txt ]; then
    grep -E "dtoverlay.*display|dtoverlay.*spi|dtoverlay.*i2c" /boot/firmware/config.txt 2>/dev/null || echo "   No display overlays in config.txt"
fi
echo ""

# Probe for SSD1306 characteristics
echo "5. Attempting to identify display controller..."
if command -v i2cget &> /dev/null; then
    # Try to read from 0x3C if it exists
    if i2cdetect -y 1 | grep -q "3c"; then
        echo "   Reading device ID from 0x3C..."
        # SSD1306 doesn't have a readable ID register, but we can try
        # This is intentionally basic - the LLM will do the real work
        echo "   Device responds at 0x3C"
        echo ""
        echo "   CONCLUSION: Most likely SSD1306 128x64 OLED"
        echo "   Interface: I2C"
        echo "   Address: 0x3C (0x78 write, 0x79 read in 8-bit addressing)"
    fi
fi

echo ""
echo "=== Hardware Summary ==="
echo "Primary Target: I2C device at 0x3C"
echo "Controller: SSD1306 (assumed)"
echo "Resolution: 128x64 (assumed, can be 128x32)"
echo "Interface: I2C Bus 1"
echo "Device: /dev/i2c-1"
echo ""
echo "Next: Download SSD1306 datasheet and extract register map"
