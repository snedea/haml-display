#!/bin/bash
#
# Brainbot → HAML Display Integration
# Connects voice/text commands to hardware through AI translation
#

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
HAML_BIN="$PROJECT_DIR/build/haml-display"
PROMPT_TEMPLATE="$PROJECT_DIR/docs/llm-prompt-template.txt"

# Colors
GREEN='\033[32m'
YELLOW='\033[33m'
CYAN='\033[36m'
RED='\033[31m'
RESET='\033[0m'

show_help() {
    echo "Brainbot → HAML Display Integration"
    echo ""
    echo "Usage:"
    echo "  $0 --load-prompt      Load HAML knowledge into brainbot"
    echo "  $0 --command \"text\"   Send command through pipeline"
    echo "  $0 --interactive      Interactive mode"
    echo "  $0 --self-aware       Demo: Display shows its own CPU temp"
    echo ""
}

load_prompt() {
    echo -e "${CYAN}Loading HAML hardware knowledge...${RESET}"
    echo ""
    echo "Add this content to your brainbot's system prompt:"
    echo ""
    echo -e "${YELLOW}═══ START SYSTEM PROMPT ═══${RESET}"
    cat "$PROMPT_TEMPLATE"
    echo -e "${YELLOW}═══ END SYSTEM PROMPT ═══${RESET}"
    echo ""
    echo "Once loaded, brainbot will understand SSD1306 register control."
}

send_command() {
    local user_input="$1"

    echo -e "${GREEN}User Command:${RESET} $user_input"
    echo ""

    # In a real integration, this would send to your brainbot LLM
    # For now, we'll show the integration pattern
    echo -e "${YELLOW}Integration Pattern:${RESET}"
    echo "  1. Send command to brainbot LLM (with HAML prompt loaded)"
    echo "  2. LLM generates JSON with i2c_sequence"
    echo "  3. Pipe JSON to: $HAML_BIN -"
    echo "  4. Hardware executes directly"
    echo ""

    # Example: If your brainbot has a CLI
    # JSON_OUTPUT=\$(echo \"\$user_input\" | your-brainbot-cli)
    # echo \"\$JSON_OUTPUT\" | \"$HAML_BIN\" -

    echo -e "${CYAN}To complete integration:${RESET}"
    echo "  Replace this script's send_command() with your brainbot invocation"
    echo "  Example:"
    echo "    JSON=\$(echo \"$user_input\" | curl -s http://localhost:YOUR_PORT/query)"
    echo "    echo \"\$JSON\" | $HAML_BIN -"
}

interactive_mode() {
    echo -e "${CYAN}╔═════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}║  Brainbot → HAML Interactive Mode      ║${RESET}"
    echo -e "${CYAN}╚═════════════════════════════════════════╝${RESET}"
    echo ""
    echo "Enter display commands in natural language."
    echo "Type 'quit' to exit."
    echo ""

    while true; do
        echo -n -e "${GREEN}> ${RESET}"
        read -r command

        if [ -z "$command" ]; then
            continue
        fi

        if [ "$command" = "quit" ] || [ "$command" = "exit" ]; then
            echo "Exiting."
            break
        fi

        send_command "$command"
        echo ""
    done
}

self_aware_demo() {
    echo -e "${CYAN}Self-Awareness Demo${RESET}"
    echo "The Pi will display its own CPU temperature on its screen."
    echo ""

    # Read CPU temperature
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        temp_raw=$(cat /sys/class/thermal/thermal_zone0/temp)
        temp_c=$((temp_raw / 1000))
        echo -e "${GREEN}CPU Temperature:${RESET} ${temp_c}°C"
        echo ""

        # In a full implementation, the LLM would:
        # 1. Convert temp_c to string: "52C"
        # 2. Generate bitmap for each character
        # 3. Create I2C sequence to display it
        # 4. Execute on hardware

        echo -e "${YELLOW}LLM would translate:${RESET}"
        echo "  \"Display CPU temperature ${temp_c}°C on the screen\""
        echo ""
        echo "  Into I2C commands that:"
        echo "    - Clear the screen"
        echo "    - Draw text bitmap for \"CPU: ${temp_c}C\""
        echo "    - Update display"
        echo ""
        echo "  Result: The Pi shows its own state on its own display"
        echo "          This is hardware self-awareness through AI"
    else
        echo -e "${RED}Cannot read CPU temperature${RESET}"
    fi
}

voice_integration_example() {
    echo "Voice Integration Example"
    echo ""
    echo "If your brainbot has voice input:"
    echo ""
    echo "  1. You speak: \"Clear the display\""
    echo "  2. Speech-to-text: \"clear the display\""
    echo "  3. Brainbot LLM (with HAML prompt): Generates JSON"
    echo "  4. haml-display: Executes I2C commands"
    echo "  5. Hardware: Display clears"
    echo ""
    echo "The entire path: Voice → AI → Silicon"
    echo "No programming. No drivers. Just intelligence."
}

# Main
case "${1:-}" in
    --load-prompt)
        load_prompt
        ;;
    --command)
        if [ -z "$2" ]; then
            echo -e "${RED}Error: --command requires text argument${RESET}"
            exit 1
        fi
        send_command "$2"
        ;;
    --interactive)
        interactive_mode
        ;;
    --self-aware)
        self_aware_demo
        ;;
    --voice-example)
        voice_integration_example
        ;;
    --help|*)
        show_help
        ;;
esac
