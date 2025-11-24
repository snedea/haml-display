# HAML Display - Quick Start Guide

## What You Have

A complete proof-of-concept system where AI translates natural language directly to hardware register commands.

## Project Location
```
/home/brainbot/homelab/haml-display/
```

## Quick Test (5 minutes)

### 1. Initialize the Display
```bash
cd /home/brainbot/homelab/haml-display
./build/haml-display test/test-init.json
```

### 2. Clear the Screen
```bash
./build/haml-display test/test-clear.json
```

### 3. Fill the Screen
```bash
./build/haml-display test/test-fill.json
```

### 4. Show Text
```bash
./build/haml-display test/test-hello.json
```

### 5. Run Full Demo
```bash
./scripts/demo.sh
```

## Integration with Your Brainbot

### Step 1: Load the Knowledge
Your LLM needs to learn the SSD1306 register map. Load this as system context:
```bash
cat docs/llm-prompt-template.txt
```

Add this to your brainbot's system prompt or context window.

### Step 2: Test Translation
Ask your brainbot (with the prompt loaded):
```
"Clear the screen"
```

It should respond with JSON containing `i2c_sequence`.

### Step 3: Execute on Hardware
Take the JSON output and run:
```bash
echo '<json-output>' | ./build/haml-display -
```

### Step 4: Voice Control
Connect your voice input to this pipeline:
```
Voice → Speech-to-Text → Brainbot LLM → haml-display → Hardware
```

## What Each File Does

```
build/haml-display              # C bridge: JSON → I2C commands
docs/ssd1306-register-map.md    # Human-readable hardware docs
docs/llm-prompt-template.txt    # Feed this to your LLM
test/*.json                     # Example commands
scripts/demo.sh                 # Full demonstration
scripts/brainbot-integration.sh # Integration helper
```

## Example Commands for Your LLM

Once the prompt is loaded, try these natural language commands:

- "initialize the display"
- "clear the screen"
- "fill the screen with white"
- "turn on pixel at position 50,30"
- "draw a horizontal line at y=32"
- "show the letter H"
- "invert the display"
- "turn display off"
- "set contrast to maximum"

The AI will translate these to proper I2C sequences.

## The Key Insight

Traditional software stack:
```
Your intent → Python code → Library → Driver → Kernel → I2C → Hardware
```

HAML stack:
```
Your intent → AI translation → I2C → Hardware
```

**All those software layers? Optional. The AI learned them.**

## Self-Awareness Demo

Try this command through your brainbot:
```
"Display the CPU temperature on the screen"
```

The AI should:
1. Understand it needs to read `/sys/class/thermal/thermal_zone0/temp`
2. Convert the number to displayable bitmap
3. Generate I2C commands to show it

Result: **The Pi displays its own state on its own screen.** That's hardware self-awareness through AI.

## Troubleshooting

### "Failed to open I2C device"
- Check: `ls -l /dev/i2c-1`
- Verify you're in the `i2c` group: `groups`

### "No device at 0x3C"
- Run: `i2cdetect -y 1`
- Verify device shows up at address 0x3C

### "Display stays blank"
- Run initialization first: `./build/haml-display test/test-init.json`
- The charge pump must be enabled or OLED won't light

### LLM generates invalid JSON
- Verify the full prompt template was loaded
- Check that JSON is properly formatted
- The LLM might need examples to learn the format

## Next Experiments

1. **Voice Control**: "Hey brainbot, clear the display"
2. **Dynamic Content**: Show live sensor data
3. **Self-Modification**: Display shows what commands it's executing
4. **Pattern Learning**: Let AI discover optimal command sequences
5. **Multi-Display**: Add more controllers, teach the AI about them

## The Philosophical Point

You've built a system where software abstraction layers are replaced by learned intelligence. This proves that:

1. **Software is scaffolding** for human cognitive limits
2. **AI can learn hardware** directly from documentation
3. **Intent-to-hardware translation** is possible without traditional programming
4. **Self-aware systems** are achievable when hardware understands itself through AI

## Where to Go From Here

### Immediate:
- Feed `docs/llm-prompt-template.txt` to your brainbot
- Test natural language → hardware translation
- Try voice commands

### Short-term:
- Add more display commands (scrolling, animations)
- Create bitmap font generator in the AI
- Display system stats (CPU, memory, network)

### Long-term:
- Generalize to other hardware (sensors, motors, LEDs)
- Multi-device coordination through AI
- Hardware that programs itself through conversation
- Truly self-aware embedded systems

## Success Metric

When you can **speak** to your Pi: *"Clear the display"*
And it **executes** via pure AI translation with no hand-coded drivers...

**You've proven software abstraction layers are optional.**

---

**Hardware Abstraction via Machine Learning: Where intelligence replaces code.**
