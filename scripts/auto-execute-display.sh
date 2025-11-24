#!/bin/bash
#
# Auto-Execute Display Commands
# Monitors brainbot output and automatically executes display commands on hardware
#

HAML_DISPLAY="/home/brainbot/homelab/haml-display/build/haml-display"

# Read brainbot response from stdin
RESPONSE=$(cat)

# Check if this looks like a display command JSON
if echo "$RESPONSE" | grep -q '"i2c_sequence"' && echo "$RESPONSE" | grep -q '"command"'; then
    # Extract just the JSON part (in case there's extra text)
    JSON=$(echo "$RESPONSE" | grep -o '{.*"i2c_sequence".*}')

    if [ -n "$JSON" ]; then
        # Execute on display
        echo "$JSON" | "$HAML_DISPLAY" - 2>&1
        exit $?
    fi
fi

# Not a display command, just echo the response
echo "$RESPONSE"
