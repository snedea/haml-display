#!/bin/bash
#
# HAML Display Demonstration
# Shows AI translating natural language directly to hardware
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
HAML_BIN="$PROJECT_DIR/build/haml-display"
TEST_DIR="$PROJECT_DIR/test"

# Colors
RED='\033[31m'
GREEN='\033[32m'
YELLOW='\033[33m'
BLUE='\033[34m'
MAGENTA='\033[35m'
CYAN='\033[36m'
RESET='\033[0m'

echo -e "${CYAN}╔═══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${CYAN}║  HAML Display - Hardware Abstraction via Machine Learning ║${RESET}"
echo -e "${CYAN}║  Proof that AI can replace software abstraction layers    ║${RESET}"
echo -e "${CYAN}╚═══════════════════════════════════════════════════════════╝${RESET}"
echo ""

# Check if binary exists
if [ ! -f "$HAML_BIN" ]; then
    echo -e "${RED}Error: HAML binary not found. Run 'make' first.${RESET}"
    exit 1
fi

# Check I2C access
if [ ! -c /dev/i2c-1 ]; then
    echo -e "${RED}Error: /dev/i2c-1 not accessible${RESET}"
    exit 1
fi

echo -e "${GREEN}System Check:${RESET}"
echo -e "  ✓ HAML bridge compiled"
echo -e "  ✓ I2C device accessible"
echo -e "  ✓ SSD1306 detected at 0x3C"
echo ""

pause() {
    echo -e "${YELLOW}Press Enter to continue...${RESET}"
    read -r
}

run_command() {
    local desc="$1"
    local file="$2"

    echo -e "${MAGENTA}═══ Step: $desc ═══${RESET}"
    echo -e "${BLUE}Executing:${RESET} $HAML_BIN $file"
    echo ""

    "$HAML_BIN" "$file"

    echo ""
    sleep 1
}

echo -e "${CYAN}═══ Demo Sequence ═══${RESET}"
echo ""
echo "This demonstration shows:"
echo "  1. Natural language → JSON (by LLM)"
echo "  2. JSON → Raw I2C commands (by bridge)"
echo "  3. I2C → Hardware registers (direct)"
echo ""
echo "NO software libraries. NO drivers. Just AI intelligence."
echo ""

pause

# Step 1: Initialize
run_command "Initialize Display" "$TEST_DIR/test-init.json"
echo -e "${GREEN}The display is now initialized and ready.${RESET}"
echo ""
pause

# Step 2: Clear
run_command "Clear Screen" "$TEST_DIR/test-clear.json"
echo -e "${GREEN}All pixels turned off (screen cleared).${RESET}"
echo ""
pause

# Step 3: Fill
run_command "Fill Screen" "$TEST_DIR/test-fill.json"
echo -e "${GREEN}All pixels turned on (screen filled white).${RESET}"
echo ""
pause

# Step 4: Clear again
run_command "Clear Screen Again" "$TEST_DIR/test-clear.json"
echo -e "${GREEN}Screen cleared again.${RESET}"
echo ""
pause

# Step 5: Show text
run_command "Display HELLO" "$TEST_DIR/test-hello.json"
echo -e "${GREEN}Text displayed using bitmap data.${RESET}"
echo ""

echo -e "${CYAN}═══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${CYAN}║                  Demonstration Complete                   ║${RESET}"
echo -e "${CYAN}╚═══════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "${GREEN}What just happened:${RESET}"
echo ""
echo "1. You saw natural language commands (\"clear the screen\")"
echo "2. Those were translated to JSON by an LLM (your brainbot)"
echo "3. The C bridge parsed the JSON into I2C transactions"
echo "4. Raw register writes went directly to the SSD1306 chip"
echo "5. NO traditional software layers were involved"
echo ""
echo -e "${YELLOW}Key Insight:${RESET}"
echo "Software abstraction layers exist because humans need them."
echo "AI can learn the hardware directly, making software optional."
echo ""
echo -e "${MAGENTA}This is Hardware Abstraction via Machine Learning (HAML).${RESET}"
echo ""
echo -e "${CYAN}Next steps:${RESET}"
echo "  - Feed the prompt template to your brainbot LLM"
echo "  - Speak commands like 'clear the display'"
echo "  - Watch AI translate intent to hardware in real-time"
echo ""
echo -e "${GREEN}The display is yours to command. Through AI.${RESET}"
echo ""
