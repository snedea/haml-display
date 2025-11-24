#!/bin/bash
# Bouncing Ball Animation - Visible bouncing effect

HAML_DISPLAY="/home/brainbot/homelab/haml-display/build/haml-display"

echo "⚽ Bouncing Ball Animation..."

# Ball bounces by growing and shrinking (simulates depth/distance)
for cycle in {1..3}; do
  echo "Bounce $cycle"

  # Ball approaching (growing)
  for size in 1 2 4 6 8 6; do
    # Clear
    echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
    sleep 0.08

    # Draw ball (growing)
    echo "{\"command\":\"ball\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -
    sleep 0.12
  done

  # Ball bouncing back (shrinking)
  for size in 6 4 2 1; do
    # Clear
    echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
    sleep 0.08

    # Draw ball (shrinking)
    echo "{\"command\":\"ball\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -
    sleep 0.12
  done
done

# Clear at end
echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -

echo "✅ Bounce complete!"
