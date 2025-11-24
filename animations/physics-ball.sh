#!/bin/bash
# Realistic Bouncing Ball Animation
HAML_DISPLAY="./build/haml-display"

echo "⚽ Bouncing ball with physics..."

# Multiple bounces, each smaller than the last
for bounce in 1 2 3 4 5; do
  # Calculate max height (decreases each bounce)
  max_size=$((300 - bounce * 40))

  # Ball drops (growing)
  for size in $(seq 10 20 $max_size); do
    echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
    sleep 0.02
    echo "{\"command\":\"ball\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -
    sleep 0.03
  done

  # Ball bounces back (shrinking)
  for size in $(seq $max_size -20 10); do
    echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
    sleep 0.02
    echo "{\"command\":\"ball\",\"i2c_sequence\":[{\"control\":\"0x40\",\"data\":[\"FILL:0xFF:$size\"]}]}" | "$HAML_DISPLAY" -
    sleep 0.03
  done
done

# Clear at end
echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
echo "✅ Done!"
