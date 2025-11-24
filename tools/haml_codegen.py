#!/usr/bin/env python3
"""
haml_codegen.py

Reads a HAML ShimSpec JSON file and generates a C shim (haml-display.c)
for an SSD1306-style device over I2C.
"""

import json
import sys
from pathlib import Path
from textwrap import indent


def load_spec(path: str) -> dict:
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def validate_spec(spec: dict) -> None:
    # Minimal sanity checks for now; expand as needed
    required_top = ["version", "device", "framebuffer", "protocol", "runtime_interface"]
    for key in required_top:
        if key not in spec:
            raise ValueError(f"Missing required top-level key: {key}")

    if spec["version"] != "haml-shim-v1":
        raise ValueError(f"Unsupported ShimSpec version: {spec['version']}")

    device = spec["device"]
    if device.get("bus") != "i2c":
        raise ValueError("This codegen currently only supports 'i2c' bus devices.")

    fb = spec["framebuffer"]
    for dim in ["width", "height", "memory_bytes", "page_size_bytes"]:
        if dim not in fb:
            raise ValueError(f"Missing framebuffer.{dim}")

    protocol = spec["protocol"]
    if "init_sequence" not in protocol or "frame_ops" not in protocol:
        raise ValueError("protocol.init_sequence and protocol.frame_ops are required.")

    # You can add more detailed validation (range checks, op_name uniqueness, etc.) here.


def render_init_sequence(spec: dict) -> str:
    """
    Generate the C code that sends the init sequence over I2C.
    Assumes you will wire up a low-level i2c_write(uint8_t addr, const uint8_t *data, size_t len).
    """
    addr = spec["device"]["address_hex"]
    steps = spec["protocol"]["init_sequence"]

    lines = []
    lines.append("void haml_display_init(void) {")
    lines.append(f"    const uint8_t addr = {addr};")
    lines.append("")
    for i, step in enumerate(steps):
        step_type = step["type"]
        bytes_list = step["bytes"]
        arr_name = f"init_step_{i}"

        # Convert hex strings like "0xAE" to C literals
        c_bytes = ", ".join(bytes_list)

        lines.append(f"    // {step.get('description', step_type + ' step ' + str(i))}")
        lines.append(f"    const uint8_t {arr_name}[] = {{ {c_bytes} }};")
        if step_type == "command":
            lines.append(f"    haml_i2c_write(addr, {arr_name}, sizeof({arr_name}));")
        elif step_type == "data":
            lines.append(f"    haml_i2c_write(addr, {arr_name}, sizeof({arr_name}));")
        else:
            lines.append(f"    // Unknown step type '{step_type}', ignoring")
        lines.append("")

    lines.append("}")
    return "\n".join(lines)


def render_apply_frame_stub(spec: dict) -> str:
    """
    Generate a note about haml_display_apply_frame().

    The actual implementation is provided separately in haml_frame_handler.c
    to allow customization of the JSON parsing logic.
    """
    return r"""
// NOTE: haml_display_apply_frame() is implemented in haml_frame_handler.c
// This allows the generated init code to remain unchanged while the
// frame handler can be customized with full JSON parsing logic.
""".strip("\n")


def render_header(spec: dict) -> str:
    """
    Render haml_display.h based on runtime_interface.
    """
    ri = spec["runtime_interface"]
    prefix = ri["function_prefix"]

    header = f"""#ifndef HAML_DISPLAY_H
#define HAML_DISPLAY_H

#include <stdint.h>

void {prefix}init(void);
int  {prefix}apply_frame(const char *json);

// Low-level I2C primitive that must be provided by the host platform.
// This is intentionally simple; you can adapt it to your existing I2C stack.
void haml_i2c_write(uint8_t addr, const uint8_t *data, uint16_t len);

#endif // HAML_DISPLAY_H
"""
    return header


def render_c_file(spec: dict) -> str:
    """
    Render full haml-display.c as a string.
    """
    init_code = render_init_sequence(spec)
    apply_frame_code = render_apply_frame_stub(spec)

    c_src = f"""#include "{spec['runtime_interface']['header_name']}"

#include <stdint.h>
#include <stddef.h>

// NOTE: haml_i2c_write(uint8_t addr, const uint8_t *data, uint16_t len)
// MUST be implemented by the host platform (e.g., using wiringPi, pigpio, etc.).

{init_code}

{apply_frame_code}
"""
    return c_src


def main():
    if len(sys.argv) != 3:
        print("Usage: haml_codegen.py <shim_spec.json> <out_dir>", file=sys.stderr)
        sys.exit(1)

    spec_path = Path(sys.argv[1])
    out_dir = Path(sys.argv[2])

    spec = load_spec(spec_path)
    validate_spec(spec)

    out_dir.mkdir(parents=True, exist_ok=True)

    header_name = spec["runtime_interface"]["header_name"]
    c_name = "haml-display.c"

    header_code = render_header(spec)
    c_code = render_c_file(spec)

    (out_dir / header_name).write_text(header_code, encoding="utf-8")
    (out_dir / c_name).write_text(c_code, encoding="utf-8")

    print(f"Generated {header_name} and {c_name} in {out_dir}")


if __name__ == "__main__":
    main()
