# HAML: Hardware Abstraction via Machine Learning

## Executive Summary

**What it is**: A system that replaces traditional hardware drivers with conversational AI.

**The bold claim**: Instead of writing C drivers, compiling kernels, or using display libraries—you simply *tell* an AI what you want to see, and it generates the raw byte sequences to control hardware directly.

**Why it matters**: This inverts 50 years of systems programming. Rather than humans learning hardware protocols, the AI learns them once and translates natural language to I2C commands forever after.

| Traditional Approach | HAML Approach |
|---------------------|---------------|
| Write C driver | Describe intent in English |
| Compile kernel module | AI generates JSON |
| Debug register configs | Iterate via conversation |
| Weeks of development | Seconds to first pixel |

---

## Detailed Technical Explanation

### The Hardware Layer

The target device is an **SSD1306 OLED display**:
- 128×64 monochrome pixels
- Connected via I2C bus at address `0x3C`
- 1024-byte framebuffer (128 × 64 ÷ 8 bits)
- Each byte controls 8 vertical pixels (one column segment)

### The Protocol

The display accepts two types of I2C transmissions:

| Control Byte | Mode | Purpose |
|--------------|------|---------|
| `0x00` | Command | Configure display (contrast, addressing, etc.) |
| `0x40` | Data | Write pixels to framebuffer |

### The HAML Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         HUMAN INTENT                                │
│                    "show a bouncing ball"                           │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         LLM (Claude)                                │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │ • Understands SSD1306 memory layout                           │  │
│  │ • Calculates byte positions for pixel coordinates             │  │
│  │ • Generates FILL directives and raw hex bytes                 │  │
│  │ • Sequences animation frames with timing                      │  │
│  └───────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         JSON COMMAND                                │
│  {"command":"ball","i2c_sequence":[{"control":"0x40",              │
│   "data":["FILL:0x00:64","0x01","FILL:0x00:959"]}]}                 │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      haml-display binary                            │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │ • Parses JSON                                                 │  │
│  │ • Expands FILL directives to raw bytes                        │  │
│  │ • Opens /dev/i2c-1                                            │  │
│  │ • Transmits to device 0x3C                                    │  │
│  └───────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      I2C BUS (Physical)                             │
│                                                                     │
│    Raspberry Pi              SSD1306 OLED                          │
│    ┌─────────┐               ┌─────────┐                           │
│    │ GPIO 2  │───── SDA ─────│ SDA     │                           │
│    │ GPIO 3  │───── SCL ─────│ SCL     │                           │
│    │ 3.3V    │───── VCC ─────│ VCC     │                           │
│    │ GND     │───── GND ─────│ GND     │                           │
│    └─────────┘               └─────────┘                           │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      PHOTONS (Output)                               │
│                                                                     │
│                         ┌───────────┐                               │
│                         │  ○        │  ← 1 pixel ball               │
│                         │           │                               │
│                         │           │                               │
│                         │           │                               │
│                         └───────────┘                               │
│                        128×64 OLED                                  │
└─────────────────────────────────────────────────────────────────────┘
```

### Memory Layout Detail

The SSD1306 framebuffer is organized as 8 horizontal "pages":

```
Page 0: pixels y=0-7    (bytes 0-127)
Page 1: pixels y=8-15   (bytes 128-255)
Page 2: pixels y=16-23  (bytes 256-383)
Page 3: pixels y=24-31  (bytes 384-511)
Page 4: pixels y=32-39  (bytes 512-639)
Page 5: pixels y=40-47  (bytes 640-767)
Page 6: pixels y=48-55  (bytes 768-895)
Page 7: pixels y=56-63  (bytes 896-1023)

Each byte = 8 vertical pixels:
  bit 0 = top pixel
  bit 7 = bottom pixel

To light pixel at (x=64, y=5):
  page = 5 ÷ 8 = 0
  bit  = 5 % 8 = 5
  byte_offset = (0 × 128) + 64 = 64
  byte_value  = 1 << 5 = 0x20
```

---

## A Novel Test Anyone Can Do At Home

### The "Conversational Driver" Experiment

**Equipment needed**:
- Raspberry Pi (any model with I2C)
- SSD1306 OLED display (~$5 on Amazon/AliExpress)
- 4 jumper wires
- Access to Claude (or similar LLM)

**The test**:

1. Wire the display (SDA→GPIO2, SCL→GPIO3, VCC→3.3V, GND→GND)
2. Compile the haml-display binary (or use any I2C tool like `i2ctransfer`)
3. Ask Claude: *"Light up the pixel at coordinates (100, 30)"*
4. Observe: Claude calculates page 3, bit 6, byte offset 484, value 0x40
5. Execute the generated command
6. **Verify**: The correct pixel illuminates

**What you're proving**:

The LLM has internalized the SSD1306 datasheet well enough to perform coordinate-to-byte translation that would traditionally require a graphics library. No `libsdl`, no `framebuffer`, no kernel driver—just conversational intent to raw hardware.

**Extend the experiment**:
- Ask for shapes: "Draw a 10×10 square at the center"
- Ask for text: "Write 'HI' using 5×7 font"
- Ask for animation: "Pulse the screen brightness up and down"

Each request tests whether the AI can synthesize the correct byte sequences without any pre-written graphics code.

---

## Invitation to Criticism and Inquiry

### This approach is intentionally provocative. We invite scrutiny.

**Potential criticisms and our responses**:

| Criticism | Response |
|-----------|----------|
| "This is slow/inefficient" | Yes. This is not for real-time graphics. It's for prototyping, education, and exploring human-hardware interaction. |
| "An LLM could hallucinate wrong bytes" | Correct. The system is not safety-critical. Verify outputs before deploying to production hardware. |
| "Traditional drivers are more reliable" | Absolutely. HAML complements, not replaces, production drivers. |
| "This only works for simple displays" | For now. The same pattern could extend to more complex peripherals with richer ShimSpecs. |

**Open questions we genuinely don't know**:

1. **Scaling**: Can this approach handle a 1920×1080 framebuffer? Probably not efficiently—but where's the boundary?

2. **Correctness**: How do we formally verify that LLM-generated byte sequences match hardware specs?

3. **Latency**: What's the minimum achievable frame time when the AI is in the loop?

4. **Abstraction ceiling**: At what complexity level does conversational control become worse than writing code?

5. **Security**: If an LLM controls hardware, what new attack surfaces emerge?

**We want to hear from**:

- Embedded systems engineers who see fatal flaws
- AI researchers interested in grounding LLMs in physical systems
- Educators who might use this to teach hardware concepts
- Skeptics who think this is a terrible idea (tell us why)

**Contact / Contribute**:

This is an open experiment. File issues, submit PRs, or fork and prove us wrong.

---

## Philosophical Note

HAML asks: *What if hardware documentation was executable?*

Every datasheet contains the knowledge needed to control a device. Traditionally, humans read datasheets and write drivers. HAML proposes that LLMs can read datasheets (or structured specs) and generate drivers on-demand, per-request, conversationally.

This is not about replacing engineers. It's about asking whether the boundary between "documentation" and "implementation" can dissolve when the reader is an AI.

---

*HAML v2 - Hardware Abstraction via Machine Learning*
*"Talk to your hardware."*
