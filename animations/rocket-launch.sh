#!/bin/bash
# Rocket Launch Animation using HAML Display
# Shows a rocket launching from bottom to top

HAML_DISPLAY="/home/brainbot/homelab/haml-display/build/haml-display"
FRAMES_DIR="/tmp/rocket-frames"

mkdir -p "$FRAMES_DIR"

echo "🚀 Creating rocket launch animation..."

# Frame 1: Rocket at bottom (page 7)
cat > "$FRAMES_DIR/frame1.json" << 'EOF'
{
  "command": "rocket frame 1",
  "description": "Rocket at bottom",
  "i2c_sequence": [{
    "control": "0x40",
    "data": ["FILL:0x00:1024"],
    "description": "clear screen"
  }]
}
EOF

# Frame 2: Rocket rising (page 6)
cat > "$FRAMES_DIR/frame2.json" << 'EOF'
{
  "command": "rocket frame 2",
  "description": "Rocket at page 6",
  "i2c_sequence": [{
    "control": "0x00",
    "data": ["0x20", "0x00", "0x21", "0x00", "0x7F", "0x22", "0x00", "0x07"],
    "description": "setup addressing"
  }]
}
EOF

# Simple approach: Create frames with rocket at different Y positions
# Using page addressing (8 pages, each is 8 pixels tall)

# Let me create a simpler visible animation
for i in {0..7}; do
  cat > "$FRAMES_DIR/rocket_page${i}.json" << EOF
{
  "command": "rocket at page $i",
  "description": "Draw rocket at position $i",
  "i2c_sequence": [
    {
      "control": "0x00",
      "data": ["0xB$i", "0x3C", "0x13"],
      "description": "set page $i, column 60"
    },
    {
      "control": "0x40",
      "data": ["0x18", "0x3C", "0x7E", "0xFF", "0xFF", "0x7E", "0x3C", "0x18"],
      "description": "rocket sprite"
    }
  ]
}
EOF
done

echo "Launching rocket animation..."

# Clear screen first
"$HAML_DISPLAY" "$FRAMES_DIR/rocket_page7.json"
sleep 0.2

# Animate from bottom (page 7) to top (page 0)
for i in {6..0}; do
  # Clear previous
  echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -
  sleep 0.1

  # Draw rocket at new position
  "$HAML_DISPLAY" "$FRAMES_DIR/rocket_page${i}.json"
  sleep 0.15
done

echo "🎉 Launch complete!"
sleep 1

# Clear screen
echo '{"command":"clear","i2c_sequence":[{"control":"0x40","data":["FILL:0x00:1024"]}]}' | "$HAML_DISPLAY" -

echo "Animation done!"
