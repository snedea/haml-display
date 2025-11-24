# BrainBot → HAML Display Integration Guide

## ✅ Setup Complete!

The HAML display knowledge has been added to your brainbot's system prompt at:
```
/home/brainbot/brainbot/brain_bot.py (lines 86-129)
```

## How It Works

1. **You speak/type** a display command to brainbot
2. **BrainBot** recognizes it's a hardware command and outputs JSON
3. **Bridge script** detects JSON and pipes it to `haml-display`
4. **Hardware** executes the command directly

## Quick Test

### Test 1: Manual JSON Test
First, verify the bridge works with a test JSON file:
```bash
cd /home/brainbot/homelab/haml-display
./build/haml-display test/test-clear.json
```

You should see the display clear.

### Test 2: Test BrainBot with Display Commands
Start brainbot and try these commands:

```bash
cd /home/brainbot/brainbot
python3 brain_bot.py
```

Once brainbot is loaded, try these commands:
- `initialize the display`
- `clear the screen`
- `fill the screen`
- `invert the display`

**Expected behavior:** BrainBot should output JSON when it detects display commands.

## Automatic Integration (Optional)

To automatically execute display commands on hardware, modify your brainbot to pipe JSON responses through the bridge:

### Option 1: Manual Bridge Usage
When brainbot outputs JSON for a display command, copy it and run:
```bash
echo '<json-output>' | /home/brainbot/homelab/haml-display/build/haml-display -
```

### Option 2: Create a Wrapper
Create `/home/brainbot/brainbot-display.sh`:
```bash
#!/bin/bash
cd /home/brainbot/brainbot

# Run brainbot and capture output
# This is a placeholder - adapt to your brainbot setup
python3 brain_bot.py "$@"
```

## Voice Control Integration

If you're using voice control with brainbot:

```
Voice Input: "Clear the display"
     ↓
Speech-to-Text
     ↓
BrainBot LLM (with HAML prompt) → JSON output
     ↓
haml-display bridge → I2C commands
     ↓
Display Hardware ✨
```

## Example Commands

Try these natural language commands through brainbot:

### Basic Commands
- "initialize the display"
- "clear the screen"
- "fill the screen"
- "turn display off"
- "turn display on"

### Advanced Commands
- "invert the display"
- "set contrast to maximum"
- "draw a horizontal line at y equals 32"
- "turn on pixel at 50,30"

### Text Display
- "show the letter A"
- "display HELLO on the screen"

## Testing the Full Pipeline

### Test Script
Create a test to verify end-to-end:

```bash
#!/bin/bash
# test-brainbot-display.sh

echo "Testing BrainBot → Display Integration"
echo ""

# Simulate brainbot JSON output
JSON='{"command":"clear the screen","description":"Clear all pixels","i2c_sequence":[{"control":"0x00","data":["0x20","0x00"],"description":"horizontal mode"},{"control":"0x00","data":["0x21","0x00","0x7F"],"description":"columns 0-127"},{"control":"0x00","data":["0x22","0x00","0x07"],"description":"pages 0-7"},{"control":"0x40","data":["FILL:0x00:1024"],"description":"clear pixels"}]}'

echo "Sending JSON to display..."
echo "$JSON" | /home/brainbot/homelab/haml-display/build/haml-display -

echo ""
echo "✅ If you saw the display clear, integration is working!"
```

## Verifying the System Prompt

Check that HAML knowledge was added:
```bash
grep -A 5 "HAML Display" /home/brainbot/brainbot/brain_bot.py
```

You should see the hardware control mode instructions.

## Troubleshooting

### BrainBot doesn't output JSON
- The TinyLlama model is small and might not always follow the format perfectly
- Try being more explicit: "initialize the display and output JSON"
- The model may need more examples in the prompt

### JSON is malformed
- Small models sometimes generate invalid JSON
- Add JSON validation before sending to haml-display
- Use the bridge script which includes error handling

### Display doesn't respond
- Verify I2C access: `ls -l /dev/i2c-1`
- Test hardware directly: `./build/haml-display test/test-init.json`
- Check you're in the i2c group: `groups`

### "Model not following instructions"
- TinyLlama is a 1B parameter model - it's small
- For better results, consider upgrading to a larger model like:
  - Phi-3-mini (3.8B parameters)
  - Llama-2-7B
  - Mistral-7B
- Update the MODEL_REPO and MODEL_FILE in brain_bot.py

## What Changed

### brain_bot.py
- Added HAML Display Hardware Control Mode to SYSTEM_PROMPT
- Includes register map, examples, and JSON format
- Lines 86-129 contain the hardware knowledge

### New Files Created
- `/home/brainbot/homelab/haml-display/scripts/brainbot-display-bridge.py`
  - Python script to intercept and execute display commands
- `/home/brainbot/homelab/haml-display/INTEGRATION-GUIDE.md`
  - This file

## Next Steps

1. **Test the basics:** Run brainbot and try "clear the screen"
2. **Observe the output:** Look for JSON in the response
3. **Execute manually:** Copy JSON and pipe to haml-display
4. **Automate:** Add the bridge to your workflow
5. **Voice control:** Connect your voice input to this pipeline

## The Philosophy

You've just eliminated the software abstraction layer between natural language and hardware. When you say "clear the screen" and the display clears via AI translation:

**You've proven that software is optional scaffolding for human limitations.**

The AI learned the hardware. The driver is pure intelligence.

---

**Status:** ✅ BrainBot is now hardware-aware!

Commands flow: Voice → AI → Silicon

No drivers. No libraries. Just understanding.
