# Bill of materials

Prices omitted on purpose. Part numbers are examples of what was used or what to look for: check datasheets before buying.

## Core modules

| Qty | Item | Notes |
|-----|------|-------|
| 1 | ESP32 DevKit v1, 30 pins (15 per side) | USB-C or micro-USB variants both work; [schematic](../datasheets/DOIT-ESP32-DevKit-V1-schematics.pdf) |
| 1 | 5 V supply, 230 V in, 3 A (Mean Well or similar) | Powers the ESP32 and the relay coil |
| 1 | **AC Detection Module**: 220 V AC opto-coupler detection board, 3-5 V supply, TTL output | 1-, 3- or 8-channel versions exist; one channel is used |
| 1 | Relay module, 1 channel, 5 V, opto-isolated, drivable at 3.3 V | Dry contact (NO/COM screw terminals) |

## Perfboard parts

| Qty | Item | Use |
|-----|------|-----|
| 2 | Resistor 100 kΩ | Divider, upper leg |
| 2 | Resistor 200 kΩ | Divider, lower leg |
| 2 | Capacitor 100 nF | Filter on the GPIO inputs |
| 1 | Small perfboard and screw terminals | |

## Wiring and protection

| Qty | Item | Notes |
|-----|------|-------|
| 4 | Wago 221 lever connectors | 3-way for +5 V, 5-way for GND, others for the M5 taps |
| 1 | Fuse holder or breaker, 1 A | On the live wire to the 5 V supply |
| 1 | Insulated enclosure(s) with cable glands | Keep mains and low voltage separated; optional 3D-printed partitioned model in [`3d-printed-case/k892m-smart-garage-enclosure.scad`](../3d-printed-case/k892m-smart-garage-enclosure.scad) |
| - | Ferrules, hook-up wire | Use properly rated ferrules on terminals 23-24 |
| optional | Screw-terminal breakout for ESP32 30-pin | Avoids Dupont wires inside the final enclosure |

## Optional / plan B

| Item | Use |
|------|-----|
| SCT-013-015 current clamp (15 A to 1 V, 3.5 mm jack) | Detects the motor through its current instead of its voltage; see [design notes](design-notes.md#plan-b-current-clamp) |
| Reed switch + magnet | Door position without tapping the limit switches |
| Photocells, camera | Required if you close the door without seeing it |
