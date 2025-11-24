# SSD1306 OLED Display Controller - Register Map
## Hardware Direct Access Documentation for LLM Translation

**Controller:** Solomon Systech SSD1306
**Interface:** I2C (Address: 0x3C)
**Resolution:** 128x64 pixels (8 pages of 128x8 bits)
**Device:** /dev/i2c-1

---

## I2C Communication Protocol

### I2C Addressing
- **7-bit Address:** 0x3C
- **8-bit Write Address:** 0x78 (0x3C << 1)
- **8-bit Read Address:** 0x79 (0x3C << 1 | 1)

### Control Byte Format
Every I2C transmission starts with a control byte:
```
Bit 7: Co (Continuation bit)
  0 = Last control byte, only data bytes follow
  1 = Another control byte follows
Bit 6: D/C# (Data/Command select)
  0 = Following byte is a COMMAND
  1 = Following byte is DATA (for display RAM)
Bits 5-0: All zeros (0b000000)
```

**Common Control Bytes:**
- `0x00` = Single command byte follows (Co=0, D/C=0)
- `0x40` = Data stream follows (Co=0, D/C=1)
- `0x80` = Command, more control bytes follow (Co=1, D/C=0)

---

## Fundamental Commands

### Display ON/OFF
- `0xAE` - Display OFF (sleep mode)
- `0xAF` - Display ON (normal mode)

### Entire Display ON
- `0xA4` - Resume to RAM content display
- `0xA5` - Entire display ON (all pixels lit, ignore RAM)

### Inverse Display
- `0xA6` - Normal display (0=OFF, 1=ON)
- `0xA7` - Inverse display (0=ON, 1=OFF)

---

## Addressing Commands

### Set Page Address (Page Addressing Mode)
- `0xB0` to `0xB7` - Set page start address (0-7)
  - `0xB0` = Page 0 (top)
  - `0xB7` = Page 7 (bottom)

### Set Column Address (Lower/Higher nibble)
- `0x00` to `0x0F` - Set lower column address (bits 0-3)
- `0x10` to `0x1F` - Set higher column address (bits 4-7)
  - Example: Column 0x2A = send `0x0A` then `0x12`

### Memory Addressing Mode
- `0x20` followed by:
  - `0x00` = Horizontal addressing mode
  - `0x01` = Vertical addressing mode
  - `0x02` = Page addressing mode (default)

---

## Hardware Configuration Commands

### Display Start Line
- `0x40` to `0x7F` - Set display start line (0-63)
  - `0x40` = Start at line 0

### Segment Remap
- `0xA0` - Column 0 mapped to SEG0
- `0xA1` - Column 127 mapped to SEG0 (flip horizontal)

### COM Output Scan Direction
- `0xC0` - Normal scan (COM0 to COM63)
- `0xC8` - Remapped scan (COM63 to COM0, flip vertical)

### Contrast Control
- `0x81` followed by `0x00` to `0xFF` (contrast value)
  - `0x7F` = Default contrast
  - `0xFF` = Maximum contrast

### Multiplex Ratio
- `0xA8` followed by `0x0F` to `0x3F`
  - `0x3F` = 64 MUX (for 128x64 display)
  - `0x1F` = 32 MUX (for 128x32 display)

### Display Offset
- `0xD3` followed by `0x00` to `0x3F`
  - `0x00` = No offset

### COM Pins Hardware Configuration
- `0xDA` followed by:
  - `0x02` = Sequential COM, disable remap (128x32)
  - `0x12` = Alternative COM, disable remap (128x64 default)

### Clock Divide Ratio / Oscillator Frequency
- `0xD5` followed by value
  - `0x80` = Default setting (divide ratio 1, freq 8)

### Pre-charge Period
- `0xD9` followed by value
  - `0xF1` = Phase 1: 15 clocks, Phase 2: 1 clock
  - `0x22` = Common setting

### VCOMH Deselect Level
- `0xDB` followed by:
  - `0x00` = ~0.65 x VCC
  - `0x20` = ~0.77 x VCC (default)
  - `0x30` = ~0.83 x VCC

### Charge Pump
- `0x8D` followed by:
  - `0x14` = Enable charge pump (required for OLED)
  - `0x10` = Disable charge pump

---

## Standard Initialization Sequence

This sequence must be executed to initialize the display:

```
Control: 0x00  (command mode)
Commands:
  0xAE        - Display OFF
  0xD5, 0x80  - Set clock divide ratio
  0xA8, 0x3F  - Set multiplex ratio (64)
  0xD3, 0x00  - Set display offset (none)
  0x40        - Set start line to 0
  0x8D, 0x14  - Enable charge pump
  0x20, 0x00  - Set memory addressing mode (horizontal)
  0xA1        - Set segment remap (flip horizontal)
  0xC8        - Set COM scan direction (flip vertical)
  0xDA, 0x12  - Set COM pins configuration
  0x81, 0x7F  - Set contrast (medium)
  0xD9, 0xF1  - Set pre-charge period
  0xDB, 0x40  - Set VCOMH deselect level
  0xA4        - Display follows RAM
  0xA6        - Normal display (not inverted)
  0xAF        - Display ON
```

---

## Display Memory Organization

### Page Structure
- Display is divided into 8 pages (rows of 8 pixels each)
- Each page is 128 bytes (one byte per column)
- Total GDDRAM: 1024 bytes (128 columns × 8 pages)

### Pixel Layout
```
Page 0: Rows 0-7    (bits: D0=row 0, D7=row 7)
Page 1: Rows 8-15
Page 2: Rows 16-23
Page 3: Rows 24-31
Page 4: Rows 32-39
Page 5: Rows 40-47
Page 6: Rows 48-55
Page 7: Rows 56-63
```

### Byte to Pixel Mapping
Each byte represents 8 vertical pixels:
```
Bit 0 (LSB) = Top pixel in 8-pixel segment
Bit 7 (MSB) = Bottom pixel in 8-pixel segment
```

Example: `0b00000001` = Top pixel ON, rest OFF
Example: `0b11111111` = All 8 pixels ON (vertical line)
Example: `0xFF` = All 8 pixels ON

---

## Common Operations

### Clear Screen
```
1. Set addressing mode to horizontal (0x20, 0x00)
2. Set column range: 0x21, 0x00, 0x7F
3. Set page range: 0x22, 0x00, 0x07
4. Send control byte: 0x40 (data mode)
5. Write 1024 bytes of 0x00
```

### Set Single Pixel at (x, y)
```
1. Calculate page = y / 8
2. Calculate bit = y % 8
3. Set page address: 0xB0 | page
4. Set column address: 0x00 | (x & 0x0F), 0x10 | (x >> 4)
5. Read-modify-write byte (or maintain framebuffer)
6. Send control: 0x40
7. Write modified byte with bit set
```

### Draw Horizontal Line (y, x1 to x2)
```
1. Calculate page = y / 8, bit_pos = y % 8
2. Set page: 0xB0 | page
3. Set start column: x1
4. Send control: 0x40
5. For each column from x1 to x2:
   Write byte with bit_pos set (1 << bit_pos)
```

### Display Text Character (5x7 bitmap)
```
1. Store character bitmaps (5 columns × 8 rows each)
2. Set page and column start position
3. Send control: 0x40
4. Write 5 bytes for character columns
5. Write 1 byte of 0x00 (spacing)
6. Advance to next character position
```

---

## Example Raw I2C Commands

### Example 1: Clear entire display
```c
// Open I2C device
int fd = open("/dev/i2c-1", O_RDWR);
ioctl(fd, I2C_SLAVE, 0x3C);

// Set horizontal addressing mode
uint8_t cmd1[] = {0x00, 0x20, 0x00};
write(fd, cmd1, 3);

// Set column range 0-127
uint8_t cmd2[] = {0x00, 0x21, 0x00, 0x7F};
write(fd, cmd2, 4);

// Set page range 0-7
uint8_t cmd3[] = {0x00, 0x22, 0x00, 0x07};
write(fd, cmd3, 4);

// Write 1024 zero bytes (in chunks)
uint8_t data[129];
data[0] = 0x40; // Data mode control byte
memset(&data[1], 0x00, 128);
for (int i = 0; i < 8; i++) {
    write(fd, data, 129);
}

close(fd);
```

### Example 2: Turn on pixel at (10, 10)
```c
// Page 1 (y=10 means page 10/8=1)
// Column 10
// Bit position: 10 % 8 = 2

uint8_t cmd[] = {
    0x00,           // Command mode
    0xB1,           // Set page 1
    0x0A,           // Lower column (10 & 0x0F)
    0x10            // Higher column (10 >> 4)
};
write(fd, cmd, 4);

// Write data with bit 2 set
uint8_t pixel[] = {0x40, 0x04}; // 0x04 = 0b00000100 (bit 2)
write(fd, pixel, 2);
```

---

## Key Insights for LLM Translation

1. **Always start with control byte** (0x00 for commands, 0x40 for data)
2. **Display memory is not readable** - maintain a framebuffer in software if needed
3. **Page addressing is fastest** for simple operations
4. **Horizontal mode is best** for bulk writes (clearing, filling)
5. **Each write advances position** automatically in horizontal mode
6. **Initialization is mandatory** before any display operations
7. **Charge pump must be enabled** (0x8D, 0x14) or display won't work

---

## Safety Considerations

- Writing invalid commands may cause display to freeze (requires power cycle)
- All register values are safe - no risk of hardware damage
- I2C bus speed is typically 400kHz (fast mode)
- Maximum I2C write is typically 32 bytes per transaction
- Always validate page (0-7), column (0-127), and bit positions (0-7)

---

## Natural Language to Command Examples

These examples show how natural language maps to register sequences:

**"initialize the display"** →
```
0x00, 0xAE, 0xD5, 0x80, 0xA8, 0x3F, 0xD3, 0x00,
0x40, 0x8D, 0x14, 0x20, 0x00, 0xA1, 0xC8,
0xDA, 0x12, 0x81, 0x7F, 0xD9, 0xF1, 0xDB, 0x40,
0xA4, 0xA6, 0xAF
```

**"clear the screen"** →
```
0x00, 0x20, 0x00,           // Horizontal mode
0x00, 0x21, 0x00, 0x7F,     // Columns 0-127
0x00, 0x22, 0x00, 0x07,     // Pages 0-7
0x40, [1024 bytes of 0x00]  // Clear all pixels
```

**"turn on pixel at 10,10"** →
```
0x00, 0xB1, 0x0A, 0x10,     // Page 1, Column 10
0x40, 0x04                   // Bit 2 set (0b00000100)
```

**"draw horizontal line at y=20 from x=0 to x=50"** →
```
0x00, 0xB2, 0x00, 0x10,     // Page 2 (20/8), Column 0
0x40, [51 bytes of 0x10]    // Bit 4 set (20%8=4, 1<<4=0x10)
```

**"fill the screen"** →
```
0x00, 0x20, 0x00,           // Horizontal mode
0x00, 0x21, 0x00, 0x7F,     // Columns 0-127
0x00, 0x22, 0x00, 0x07,     // Pages 0-7
0x40, [1024 bytes of 0xFF]  // All pixels ON
```

**"show letter 'A' at position (0,0)"** →
```
// 5x7 bitmap for 'A': 0x7E, 0x11, 0x11, 0x11, 0x7E
0x00, 0xB0, 0x00, 0x10,     // Page 0, Column 0
0x40, 0x7E, 0x11, 0x11, 0x11, 0x7E  // Character data
```

---

## Document End

This register map provides all necessary information for an LLM to translate natural language commands into SSD1306 hardware register operations without any software abstraction layer.
