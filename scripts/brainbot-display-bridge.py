#!/usr/bin/env python3
"""
BrainBot Display Bridge
Intercepts brainbot's JSON output for display commands and executes them on hardware
"""

import sys
import json
import subprocess
import re

HAML_DISPLAY = "/home/brainbot/homelab/haml-display/build/haml-display"

def is_display_command(text):
    """Check if text contains a display-related command."""
    display_keywords = [
        "display", "screen", "oled", "clear", "fill", "pixel",
        "show", "draw", "initialize", "init", "invert", "contrast"
    ]
    text_lower = text.lower()
    return any(keyword in text_lower for keyword in display_keywords)

def extract_json(text):
    """Extract JSON object from text."""
    # Try to find JSON object in the text
    json_pattern = r'\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}'
    matches = re.findall(json_pattern, text, re.DOTALL)

    for match in matches:
        try:
            # Try to parse as JSON
            data = json.loads(match)
            # Check if it has the expected structure
            if "command" in data and "i2c_sequence" in data:
                return data
        except json.JSONDecodeError:
            continue

    return None

def execute_on_display(json_data):
    """Execute JSON command on the display hardware."""
    try:
        # Convert back to JSON string
        json_str = json.dumps(json_data)

        # Execute haml-display with the JSON
        result = subprocess.run(
            [HAML_DISPLAY, "-"],
            input=json_str.encode(),
            capture_output=True,
            timeout=10
        )

        if result.returncode == 0:
            print("\n✅ Command executed on display hardware!")
            print(result.stdout.decode())
            return True
        else:
            print(f"\n❌ Display execution failed: {result.stderr.decode()}")
            return False

    except Exception as e:
        print(f"\n❌ Error executing display command: {e}")
        return False

def main():
    """Main bridge function."""
    if len(sys.argv) < 2:
        print("Usage: brainbot-display-bridge.py <brainbot_response>")
        sys.exit(1)

    # Get the brainbot response
    response = " ".join(sys.argv[1:])

    # Check if this is a display command
    if is_display_command(response):
        # Try to extract JSON
        json_data = extract_json(response)

        if json_data:
            print("🔍 Display command detected!")
            print(f"📝 Command: {json_data.get('command', 'unknown')}")
            print(f"📄 Description: {json_data.get('description', 'none')}")

            # Execute on hardware
            success = execute_on_display(json_data)

            if success:
                print("\n🎉 Hardware control via AI translation complete!")

            return 0 if success else 1
        else:
            print("⚠️ Display keywords detected but no valid JSON found")
            print("Response:", response)
            return 1
    else:
        # Not a display command, just print the response
        print(response)
        return 0

if __name__ == "__main__":
    sys.exit(main())
