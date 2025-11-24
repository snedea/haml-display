#!/bin/bash
#
# Test BrainBot → HAML Display Integration
# Simulates the full pipeline without requiring actual brainbot interaction
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
HAML_BIN="$PROJECT_DIR/build/haml-display"

# Colors
GREEN='\033[32m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

echo -e "${CYAN}╔═══════════════════════════════════════════════════════╗${RESET}"
echo -e "${CYAN}║  Testing BrainBot → HAML Display Integration        ║${RESET}"
echo -e "${CYAN}╚═══════════════════════════════════════════════════════╝${RESET}"
echo ""

# Check if binary exists
if [ ! -f "$HAML_BIN" ]; then
    echo -e "${RED}Error: haml-display not found. Run 'make' first.${RESET}"
    exit 1
fi

echo -e "${GREEN}Step 1: Simulating BrainBot receiving command${RESET}"
echo -e "${YELLOW}User says:${RESET} \"clear the screen\""
echo ""

echo -e "${GREEN}Step 2: BrainBot (with HAML prompt) generates JSON${RESET}"
JSON='{"command":"clear the screen","description":"Clear all pixels","i2c_sequence":[{"control":"0x00","data":["0x20","0x00"],"description":"horizontal mode"},{"control":"0x00","data":["0x21","0x00","0x7F"],"description":"columns 0-127"},{"control":"0x00","data":["0x22","0x00","0x07"],"description":"pages 0-7"},{"control":"0x40","data":["FILL:0x00:1024"],"description":"clear pixels"}]}'

echo "JSON Output:"
echo "$JSON" | python3 -m json.tool
echo ""

echo -e "${GREEN}Step 3: Piping JSON to haml-display bridge${RESET}"
sleep 1

# Execute
echo "$JSON" | "$HAML_BIN" -

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════${RESET}"
echo -e "${GREEN}✅ Integration Test Complete!${RESET}"
echo ""
echo "What just happened:"
echo "  1. User command: \"clear the screen\""
echo "  2. AI generated JSON with I2C commands"
echo "  3. Bridge executed commands on hardware"
echo "  4. Display cleared via AI translation"
echo ""
echo "No drivers. No libraries. Just AI → Hardware."
echo ""
echo -e "${YELLOW}Try it yourself:${RESET}"
echo "  1. Start brainbot: cd /home/brainbot/brainbot && python3 brain_bot.py"
echo "  2. Type: \"clear the screen\""
echo "  3. Copy the JSON output"
echo "  4. Run: echo '<json>' | $HAML_BIN -"
echo ""
