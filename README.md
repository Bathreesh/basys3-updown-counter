# 🔢 Basys 3 Up/Down Counter — 4-Digit Decimal Display (Verilog)

A push-button controlled up/down counter implemented in Verilog for the **Digilent Basys 3 FPGA board**, displaying a 4-digit decimal count (0000–9999) on the onboard 7-segment display.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Hardware Requirements](#hardware-requirements)
- [Pin Assignments](#pin-assignments)
- [Project Structure](#project-structure)
- [Module Descriptions](#module-descriptions)
- [How It Works](#how-it-works)
- [Getting Started](#getting-started)
- [Simulation](#simulation)
- [Common Issues](#common-issues)
- [License](#license)

---

## Overview

This project implements a **16-bit up/down counter** on the Basys 3 FPGA (Artix-7 XC7A35T) using Verilog HDL. Two onboard push buttons increment or decrement the count, which is displayed in **decimal** across all four digits of the 7-segment display.

Key design decisions:
- **Debouncing logic** prevents false triggers from bouncy button contacts
- **Rising-edge detection** ensures exactly one count change per button press
- **Double Dabble (BCD conversion)** converts binary count to decimal for display
- **Multiplexed display driver** cycles through all 4 digits at ~1 kHz

---

## Features

- ✅ Count range: **0000 to 9999** with wraparound
- ✅ Push-button controlled — **no switch toggling needed**
- ✅ **Debounced** inputs (prevents multiple counts per press)
- ✅ **Decimal** display (not hex)
- ✅ Clean **4-digit multiplexed 7-segment** output
- ✅ Modular Verilog design (easy to extend)

---

## Hardware Requirements

| Component | Details |
|---|---|
| FPGA Board | Digilent Basys 3 |
| FPGA Chip | Xilinx Artix-7 XC7A35TCPG236-1 |
| Display | 4-digit 7-segment (onboard) |
| Input | 2 onboard push buttons (BTNU, BTND) |
| Clock | 100 MHz onboard oscillator |
| Tool | Xilinx Vivado (2020.x or later recommended) |

---

## Pin Assignments

### Push Buttons

| Signal | Pin | Button | Function |
|---|---|---|---|
| `btn_up` | T18 | BTNU (Up) | Increment count |
| `btn_down` | U17 | BTND (Down) | Decrement count |

### 7-Segment Display — Segments (active LOW)

| Signal | Pin | Segment |
|---|---|---|
| `seg[0]` | W7 | a |
| `seg[1]` | W6 | b |
| `seg[2]` | U8 | c |
| `seg[3]` | V8 | d |
| `seg[4]` | U5 | e |
| `seg[5]` | V5 | f |
| `seg[6]` | U7 | g |

### 7-Segment Display — Anodes (active LOW)

| Signal | Pin | Digit Position |
|---|---|---|
| `an[0]` | U2 | Rightmost (ones) |
| `an[1]` | U4 | Tens |
| `an[2]` | V4 | Hundreds |
| `an[3]` | W4 | Leftmost (thousands) |

### Clock

| Signal | Pin |
|---|---|
| `clk` | W5 |

---

## Project Structure

```
basys3-updown-counter/
│
├── src/
│   ├── top.v               # Top-level module (connects everything)
│   ├── debounce.v          # Push button debouncer (~10ms filter)
│   ├── edge_detect.v       # Rising edge pulse generator
│   ├── bcd_convert.v       # Binary to BCD (Double Dabble algorithm)
│   └── seg7_controller.v   # Multiplexed 7-segment display driver
│
├── constraints/
│   └── basys3.xdc          # Vivado pin constraint file
│
└── README.md
```

---

## Module Descriptions

### `top.v` — Top-Level Module
Instantiates and wires all submodules. Contains the counter register (14-bit, 0–9999) and the internal clock divider for the display refresh clock (~1 kHz).

### `debounce.v` — Button Debouncer
Filters out contact bounce on push buttons using a counter-based approach. The button output only changes state after the input has remained stable for ~10 ms (at 100 MHz clock).

```
btn_in (bouncy) ──► [Debounce] ──► btn_out (clean)
```

### `edge_detect.v` — Rising Edge Detector
Detects the rising edge of the debounced button signal and outputs a **single clock-cycle pulse**. This ensures that holding the button does not continuously increment the counter.

```
btn_out (level) ──► [Edge Detect] ──► pulse (1 cycle HIGH)
```

### `bcd_convert.v` — Binary to BCD Converter
Uses the **Double Dabble (shift-and-add-3)** algorithm to convert a 14-bit binary value (0–9999) into four 4-bit BCD digits: thousands, hundreds, tens, and ones.

### `seg7_controller.v` — Display Driver
Cycles through the 4 digits at ~1 kHz using a 2-bit counter, enabling one anode at a time (active LOW) and driving the corresponding segment pattern. Supports decimal digits 0–9 only.

---

## How It Works

```
BTNU (T18) ──► Debounce ──► Edge Detect ──┐
                                           ├──► 14-bit Counter (0–9999) ──► BCD Convert ──► 7-Seg Driver ──► Display
BTND (U17) ──► Debounce ──► Edge Detect ──┘
```

1. Each button press is **debounced** and converted to a **single pulse**
2. The **counter** increments on UP pulse, decrements on DOWN pulse
3. Counter wraps: `9999 + 1 = 0000` and `0000 - 1 = 9999`
4. The **BCD converter** splits the binary count into 4 decimal digits
5. The **display driver** multiplexes across all 4 digits at high speed so they appear simultaneously lit

---

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/<your-username>/basys3-updown-counter.git
cd basys3-updown-counter
```

### 2. Open in Vivado

1. Launch **Vivado** → **Open Project** or create a new RTL project
2. Target part: `xc7a35tcpg236-1`
3. Add all `.v` files from `src/` as design sources
4. Add `constraints/basys3.xdc` as a constraint source
5. Set `top.v` as the **Top Module** (right-click → Set as Top)

### 3. Synthesize & Implement

```
Flow Navigator → Run Synthesis → Run Implementation → Generate Bitstream
```

### 4. Program the Board

1. Connect Basys 3 via USB
2. Flow Navigator → **Open Hardware Manager** → Open Target → Auto Connect
3. Click **Program Device** → select the `.bit` file → Program

---

## Simulation

To simulate in Vivado:

1. Add a testbench file targeting `top.v`
2. Apply simulated clock (10 ns period) and button pulse signals
3. Run **Behavioral Simulation** to verify counter and display logic before programming

A basic testbench outline:

```verilog
module tb_top;
    reg clk = 0, btn_up = 0, btn_down = 0;
    wire [3:0] an;
    wire [6:0] seg;

    top uut(.clk(clk), .btn_up(btn_up), .btn_down(btn_down), .an(an), .seg(seg));

    always #5 clk = ~clk; // 100MHz

    initial begin
        #100 btn_up = 1;
        #200 btn_up = 0;
        #500 btn_down = 1;
        #200 btn_down = 0;
        #1000 $finish;
    end
endmodule
```

---

## Common Issues

| Problem | Likely Cause | Fix |
|---|---|---|
| Counter jumps by 2–3 per press | Missing debounce | Ensure `debounce.v` is instantiated |
| Display shows hex (A–F) | Wrong seg decoder | Use decimal-only case in `seg7_controller.v` |
| All segments always ON | Anode/segment polarity wrong | Check active LOW logic in XDC and module |
| Display flickers badly | Refresh rate too low | Reduce `cnt_disp` threshold (e.g., `24_999` for 2 kHz) |
| Synthesis error: top not found | Top module not set | Right-click `top.v` → Set as Top |
| Bitstream programs but nothing happens | Wrong pin in XDC | Double-check T18 = BTNU, U17 = BTND |

---

## License

This project is open source under the [MIT License](LICENSE).

---

> Built with ❤️ using Verilog HDL on Digilent Basys 3 (Xilinx Artix-7)
