# Notes on the TAU K892M board

What this project relies on, and what was measured. Based on the TAU installation guide [*D-MNL0K892M rev. 21 (SW 3.10)* (IT)](../datasheets/scheda-controllo-D_MNL0K892M_IT.pdf) and on measurements on **one installation**. It does not replace the official manual: always check it against your board.

## What this project assumes

- TAU **K892M** control board (software 3.10) driving one or two single-phase 230 V tilting-door motors.
- Limit switches installed and wired to connector **M5**, with the board's logic at **5 V** (verify, see [commissioning](commissioning.md#1-measurements-before-wiring-anything)).
- The board is **not** a replacement for an older model (those use a 3-screw terminal instead of M5).
- DIP switches as in the reference installation (all off), or at least: automatic closing off.

## Terminals used or relevant

| Terminal | Function (per the manual) | Used in this project |
|----------|---------------------------|----------------------|
| 1-2 | Mains 230 V AC, 1 = live, 2 = neutral | Tap for the 5 V supply (fused) |
| 3-4 | Courtesy light output, 230 V | No |
| 5-6 | Flashing light output, 230 V, max 20 W | **No** (see [design notes](design-notes.md#why-not-the-flashing-light-output)) |
| 11-12 | Auxiliary 24 V AC, fuse F1 500 mA (photocells etc.) | No (not loaded) |
| 14-15 | Safety edge / photocells, N.C. | Not touched |
| 16-17 | STOP, N.C. | Not touched (jumpered) |
| **16-18** | **START / open-close, N.O.** | **Relay contact in parallel** |
| 19-20-21 | Motor 1: 19 closing phase, 20 common, 21 opening phase | No |
| **22-23-24** | **Motor 2: 22 closing phase, 23 common, 24 opening phase** | **AC Detection Module on 23-24** |
| **M5** | Pin 1 STOP button, pin 2 START button, **pin 3 GND, pin 4 FCC (closing limit), pin 5 FCA (opening limit)** | **Pins 3, 4, 5 tapped through voltage dividers** |
| M9 | Encoder: COM (blue), +5 V (brown), signal (white) | No (encoder unplugged, DIP 8 off) |

The motors run on a capacitor (16 µF between the two phase terminals), so **both phase terminals are energised in both directions**.

## DIP switches (reference installation: all OFF)

| DIP | Function | Value | Effect on this project |
|-----|----------|-------|------------------------|
| 1 | Automatic closing | OFF | Keep off |
| 2 | 2/4 steps | OFF | **Step-by-step**: open, stop, close, stop... |
| 3 | No reverse | OFF | - |
| 4 | Slow-down | OFF | Working time set with the TL trimmer |
| 5 | Pre-flash | OFF | Not used |
| 8 | Encoder | OFF | Keep off until an encoder is wired to the board |
| 9 | Resistive safety edge | OFF | - |
| 10 | Built-in push buttons | OFF (buttons enabled) | - |

With DIP 2 off, a START pulse stopped mid-travel always goes in the direction opposite to the last movement. That is why the firmware needs the `go_to` script (see the [README](../README.md#how-direction-is-handled)).

## Measurements on the reference installation

### Limit switches (M5, relative to pin 3)

| Door position | FCC (pin 4) | FCA (pin 5) |
|---------------|-------------|-------------|
| Closed | 5 V | 0 V |
| Mid-travel | 0 V | 0 V |
| Open | 0 V | 5 V |

So **5 V = limit reached**, and the three states are distinguishable.

### START input

| Measurement | Value |
|-------------|-------|
| M16-M17 | shorted (N.C. STOP input closed) |
| M16-M18, board powered | 5 V |
| M18-M16, board unpowered | 10.2 kΩ |
| Brief (~0.5 s) contact between M16 and M18 | Same as pressing the START/STOP button |

M18 is a 5 V logic input with a pull-up, drawing about 0.5 mA.

### Motor terminals (measured on motor 1, 19-20 and 20-21)

| Condition | Voltage |
|-----------|---------|
| Idle | 0 V |
| Moving (either direction) | about 160 V AC on both pairs |

Direction cannot be derived from the voltage. The AC Detection Module was proven on motor 1 and then installed on motor 2 (terminals 23-24) for mechanical convenience: both motors start together.

### Isolation

Pin 3 of M5 and M16 are isolated from the mains neutral and earth (the board has a mains-to-24 V transformer), so the ESP32 ground can be connected to pin 3.
