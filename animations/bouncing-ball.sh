#!/bin/bash
# Simple Bouncing Ball Animation
# Uses single-entry commands to work around parser bug

HAML_DISPLAY="/home/brainbot/homelab/haml-display/build/haml-display"

echo "⚽ Creating bouncing ball animation..."

# Initialize display
"$HAML_DISPLAY" test/test-init.json
sleep 0.5

echo "Ball bouncing across screen..."

# Create a simple horizontal bouncing effect
# Ball moves left to right by filling progressively more pixels

for frame in {1..10}; do
  # Clear screen
  echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -

  sleep 0.1

  # Draw "ball" - a block of pixels that grows/moves
  size=$((frame * 12))
  echo "{\"command\":\"ball frame $frame\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -

  sleep 0.15
done

# Bounce back
for frame in {10..1}; do
  # Clear screen
  echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -

  sleep 0.1

  # Draw "ball" shrinking back
  size=$((frame * 12))
  echo "{\"command\":\"ball frame $frame\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -

  sleep 0.15
done

# Clear at end
echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -

echo "✅ Animation complete!"
