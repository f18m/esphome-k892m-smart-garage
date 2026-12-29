# Wiring

> [!WARNING]
> Work with the **mains disconnected**. Terminals 1-6 and 19-24 and the 5 V supply input are at 230 V. Read [safety.md](safety.md).

Wire numbers **W1-W22** are the same as in the diagrams.

![ESP32 pinout](images/esp32-pinout.svg)

![System wiring](images/system-wiring.svg)

## Wire list

| Wire | From | To |
|------|------|----|
| W1 | Perfboard, closed-limit divider output | ESP32 D32 |
| W2 | Perfboard, open-limit divider output | ESP32 D33 |
| W3 | AC Detection Module OUT | ESP32 D27 |
| W4 | ESP32 3V3 | AC Detection Module VCC |
| W5 | ESP32 D26 | Relay module IN |
| W6 | +5 V node | ESP32 VIN |
| W7 | GND node | ESP32 GND |
| W8 | K892M M5 pin 4 (FCC) | Perfboard closed-limit input |
| W9 | K892M M5 pin 5 (FCA) | Perfboard open-limit input |
| W10 | K892M M5 pin 3 (GND) | Perfboard GND |
| W11 | Perfboard GND | GND node |
| W12 | K892M terminal 23 (motor 2 common) | AC Detection Module input |
| W13 | K892M terminal 24 (motor 2 opening phase) | AC Detection Module input |
| W14 | AC Detection Module GND | GND node |
| W15 | Relay COM | K892M M16 |
| W16 | Relay NO | K892M M18 |
| W17 | +5 V node | Relay VCC |
| W18 | GND node | Relay GND |
| W19 | K892M terminal 1 (live), through a 1 A fuse | 5 V supply L |
| W20 | K892M terminal 2 (neutral) | 5 V supply N |
| W21 | 5 V supply +5 V | +5 V node |
| W22 | 5 V supply GND | GND node |

Junctions: a **3-way** Wago for +5 V (W6, W17, W21) and a **5-way** Wago for GND (W7, W11, W14, W18, W22).

## ESP32 GPIO map (DevKit v1, 30 pins)

| GPIO | Function | Direction |
|------|----------|-----------|
| 32 | Closed limit switch (after divider) | Input, no internal pull-up |
| 33 | Open limit switch (after divider) | Input, no internal pull-up |
| 27 | AC Detection Module output (low = motor running) | Input |
| 26 | Relay module input | Output |
| 3V3 | AC Detection Module supply | Power |
| 0, 2, 12, 15 | **Do not use** (strapping pins, undefined state at boot) | - |

Pin order differs between DevKit variants: check the silkscreen labels (D32, D33, D26, D27, VIN, 3V3, GND) on your board and compare with the [DOIT ESP32 DevKit v1 schematic](../datasheets/DOIT-ESP32-DevKit-V1-schematics.pdf).

## Limit switch dividers (M5 to ESP32)

Tap pins 3, 4 and 5 of M5 **in parallel, close to the board, without disconnecting anything**. One divider per signal:

```
M5 pin 4 (or 5) ──[ 100 kΩ ]──┬──── GPIO32 (or GPIO33)
                               │
                            [ 200 kΩ ]    [ 100 nF ] from GPIO to GND
                               │
M5 pin 3 (GND) ────────────────┴──── ESP32 GND
```

| Item | Value |
|------|-------|
| GPIO voltage with 5 V in | about 3.3 V |
| Load on the board's line | about 300 kΩ |
| Internal pull-up | Disabled (`mode: INPUT`) |

- **Do not use a BSS138 level-shifter module**: its on-board pull-up resistors would load the board's signal lines.
- Keep wires short and away from mains cables.

## AC Detection Module (motor running)

| Module side | Connection | Wire |
|-------------|------------|------|
| 230 V input (2-pole screw terminal of one channel) | Terminals **23** and **24** of the K892M, in parallel with motor 2 | W12, W13 |
| VCC | ESP32 **3V3** | W4 |
| GND | GND node | W14 |
| OUT | GPIO27 | W3 |

- The module used here is a generic 220 V opto-coupler AC detection board (3 channels, 3-5 V supply, TTL output). One channel is enough.
- Behaviour with a 3.3 V supply: **output high when the motor is stopped, low while it is running**, in both directions. The firmware uses `mode: INPUT` and `inverted: true`.
- Measured motor voltage is about 160 V AC while running, below the module's rating; check yours (see [commissioning](commissioning.md)).
- It draws a fraction of a milliampere and does not disturb the motor or its capacitor.
- The high-voltage side (white frame on the board) is live when powered: **do not touch it**. Keep a visible gap between the 230 V and low-voltage areas and mount it in an insulated enclosure.
- Terminals 23-24 carry motor current: add the module wires to the same terminal with proper ferrules or use mains-rated connectors, firmly fixed.

## Relay module

| Signal | Connection | Wire |
|--------|------------|------|
| GPIO26 | IN | W5 |
| VCC (coil) | +5 V node | W17 |
| GND | GND node | W18 |
| COM contact | M16 | W15 |
| NO contact | M18 | W16 |

- Use an **opto-isolated** module that can be driven at 3.3 V. Follow the module's instructions: some have a jumper that separates the input supply (VCC) from the coil supply (JD-VCC). Check the trigger polarity (active high or low) and set `inverted:` for the relay switch accordingly.
- The dry contact is galvanically isolated, so no ground link with M16 is needed.
- **Contact reliability:** the contact switches 5 V at about 0.5 mA. Standard relay contacts may oxidise over time at such low currents. If commands start to be missed, replace the relay with a small-signal relay (gold contacts) or an NPN transistor on the perfboard: GPIO26 → 1 kΩ → base, base → 100 kΩ → GND, collector to M18, emitter to M16 (only if M16 and the ESP32 ground are the same isolated node).
- The relay must always start OFF. Verify with a reboot test that it does not click at boot.

## Power

- A 230 V to 5 V supply (Mean Well, 3 A in the reference build) feeds the ESP32 (VIN pin) and the relay coil.
- Take its mains input from terminals 1-2 of the K892M, **with a 1 A fuse or breaker** on the live wire (the board's own 6.3 A fuse does not protect this wiring).
- **Do not power the ESP32 from the board's 24 V AUX output.**
- Do not connect USB and VIN at the same time unless your board has the protection diode.
- Keep the 230 V parts separated from the low-voltage parts in separate or partitioned insulated enclosures. The 3D-printed enclosure model [`3d-printed-case/k892m-smart-garage-enclosure.scad`](../3d-printed-case/k892m-smart-garage-enclosure.scad) provides a 240 × 100 × 75 mm partitioned box with an internal 230 V divider wall, standoffs for all four PCBs (with taller 35 mm standoffs under the ESP32) and two 15 × 15 mm terminal blocks (`5V` / `3.3V`), side mounting holes for the Mean Well supply, embossed floor labels, and a `view` switch (`"print"`, `"assembled"`, `"base"`, `"lid"`, `"layout"`).
