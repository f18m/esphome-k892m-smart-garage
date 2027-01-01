# esphome-k892m-smart-garage

**Smart garage door for the TAU K892M control board (ESP32 + ESPHome + Home Assistant)**

Add Home Assistant status and control to a tilting garage door driven by a **TAU K892M** control board, using an ESP32 running [ESPHome](https://esphome.io).

The board's own logic and safety functions are **not modified**. The ESP32 only *observes* the board (limit switches and motor voltage) and presses its START/STOP input through a dry contact, exactly like the wall button does.

> [!WARNING]
> This project involves **230 V mains wiring** and a motorised door. Only build it if you are qualified to work on mains installations. It has **not** been tested or certified against EN 12453 / EN 12445. Read [docs/safety.md](docs/safety.md) before touching anything. Use at your own risk.

## What you get

![Smart garage installation overview](docs/photos/overview.jpg)

More installation and board photos are in the [hardware photos](docs/photos.md) page.

- A Home Assistant **cover** with Open / Close / Stop. Open and Close really choose the direction, even when the door is stopped mid-travel (see [How direction is handled](#how-direction-is-handled)).
- **Door state** text sensor: `Closed`, `Opening`, `Open`, `Closing`, `Stopped mid-travel`.
- **Door moving** binary sensor, from the motor voltage.
- **Closed / open limit switch** binary sensors.
- A **pulse button** that simulates a press of the START/STOP button.
- Fail-safe behaviour: the relay is forced off at boot, commands are always short timed pulses, and a Wi-Fi drop or ESP32 reboot cannot start the door.
- Works alongside the original remotes and wall button: state tracking is based on what the door actually does.

## How it works

| Need | Signal used | How it is read |
|------|-------------|----------------|
| Open / closed / mid-travel | The board's limit-switch signals on connector **M5** (5 V logic) | Two high-impedance voltage dividers (100 k + 200 k) into ESP32 inputs |
| Motor running | Voltage across motor 2 terminals **23-24** | An isolated *AC Detection Module* (opto-coupler) in parallel with the motor |
| Direction | Not available from the motor voltage | Inferred in software from the last limit switch and the step-by-step logic |
| Command | START input **M16-M18** (5 V, ~0.5 mA) | A relay module dry contact in parallel with the existing button |

```mermaid
flowchart LR
    subgraph BOARD["TAU K892M"]
        M5["M5 limit switches<br/>PIN3 GND / PIN4 / PIN5"]
        MOT["Motor 2 terminals 23-24"]
        START["START input M16-M18"]
    end
    subgraph MODS["Modules"]
        DIV["Perfboard<br/>2 voltage dividers"]
        ACD["AC Detection Module<br/>opto-isolated"]
        REL["Relay module<br/>dry contact"]
        PSU["5 V supply<br/>230 V to 5 V"]
    end
    ESP["ESP32 DevKit v1<br/>ESPHome"]
    HA["Home Assistant"]

    M5 --> DIV --> ESP
    MOT --> ACD --> ESP
    ESP --> REL --> START
    PSU --> ESP
    PSU --> REL
    ESP <-->|"Wi-Fi"| HA
```

Detailed wiring diagrams:

| ESP32 pinout | System wiring |
|--------------|---------------|
| ![ESP32 pinout](docs/images/esp32-pinout.svg) | ![System wiring](docs/images/system-wiring.svg) |

## Repository layout

```
.
├── README.md
├── LICENSE
├── SAFETY.md                                  -> docs/safety.md
├── 3d-printed-case/
│   └── k892m-smart-garage-enclosure.scad      OpenSCAD model for the partitioned enclosure
├── datasheets/
│   ├── DOIT-ESP32-DevKit-V1-schematics.pdf    ESP32 DevKit v1 schematic
│   └── scheda-controllo-D_MNL0K892M_IT.pdf    TAU K892M installation guide (IT, rev. 21)
├── docs/
│   ├── k892m-notes.md                         board terminals, DIP switches, measurements
│   ├── wiring.md                              wire list W1-W22, GPIO map, circuits
│   ├── enclosure.md                           3D-printed enclosure model and layout
│   ├── bill-of-materials.md
│   ├── commissioning.md                       measurements before wiring, test checklist
│   ├── design-notes.md                        decisions, what did not work, alternatives
│   ├── safety.md
│   ├── photos.md                               installation and board photos
│   ├── photos/                                 installation and K892M hardware photos
│   └── images/                                 wiring diagrams (SVG) and enclosure renders (PNG)
└── esphome/
    ├── garage-tau.yaml                        firmware configuration
    └── secrets.yaml.example
```

## Quick start

0. **Get the project:**
   ```bash
   git clone https://github.com/<your-user>/esphome-k892m-smart-garage.git
   cd esphome-k892m-smart-garage
   ```
1. **Check that your installation matches** [what this project assumes](docs/k892m-notes.md#what-this-project-assumes). In particular: K892M, limit switches installed, and 5 V on the M5 limit signals.
2. **Take the measurements** in [docs/commissioning.md](docs/commissioning.md) *before* connecting anything.
3. **Wire the electronics** following [docs/wiring.md](docs/wiring.md) and the [bill of materials](docs/bill-of-materials.md). Reference hardware PDFs live in [`datasheets/`](datasheets/).
4. **Prepare the enclosure** either buying a suitable box or 3D-printing the parametric OpenSCAD model described in [docs/enclosure.md](docs/enclosure.md).
Install the electronics into the enclosure and hook that to the garage door.
5. **Prepare the secrets:**
   ```bash
   cp esphome/secrets.yaml.example esphome/secrets.yaml
   openssl rand -base64 32      # paste the output as api_encryption_key
   ```
6. **Flash** (first time over USB, then over the air):
   ```bash
   esphome run esphome/garage-tau.yaml
   ```
   Then add the device in Home Assistant (ESPHome integration) using the same encryption key.
7. **Run the commissioning checklist** in [docs/commissioning.md](docs/commissioning.md). Do not skip the safety tests.

## Home Assistant entities

| Entity | Type | Description |
|--------|------|-------------|
| Garage door | cover | Open / Close / Stop |
| Door state | text sensor | Closed, Opening, Open, Closing, Moving, Stopped mid-travel |
| Door moving | binary sensor | On while the motor is powered |
| Door open | binary sensor | Off only when the closed limit switch is reached |
| Closed limit switch / Open limit switch | binary sensor | On when the limit is reached |
| Door pulse | button | One START/STOP pulse (500 ms) |
| Wi-Fi signal, uptime | diagnostic | For commissioning |

## Configuration

Tunable values live in the `substitutions:` block of [`esphome/garage-tau.yaml`](esphome/garage-tau.yaml):

| Substitution | Default | Meaning |
|--------------|---------|---------|
| `pin_limit_closed` / `pin_limit_open` | GPIO32 / GPIO33 | Limit switch inputs (after the voltage dividers) |
| `pin_motor_sense` | GPIO27 | AC Detection Module output (low = motor running) |
| `pin_relay` | GPIO26 | Relay module input |
| `pulse_length` | 500ms | START/STOP pulse length |
| `motor_off_delay` | 300ms | Debounce before "motor stopped"; covers 50 Hz zero crossings |

## How direction is handled

With all DIP switches off, the K892M works **step by step**: *open → stop → close → stop → ...*. Every START pulse reverses the last movement, so a single pulse from a mid-travel stop always goes in the direction *opposite* to the last one.

The firmware tracks the last direction and the `go_to` script sends the number of pulses needed:

| Situation | Request | Pulses |
|-----------|---------|--------|
| At a limit switch | Opposite side | 1 |
| At a limit switch | Already there | 0 |
| Stopped mid-travel, last move was the *opposite* direction | Open or Close | 1 |
| Stopped mid-travel, last move was the *same* direction | Open or Close | 3 (door starts the wrong way, stops, then goes the right way) |
| Moving in the requested direction | Open or Close | 0 |
| Moving in the opposite direction | Open or Close | 2 (stop, then restart) |

Between pulses the script waits for the motor to change state; if the door does not respond within 5 s the sequence is aborted. In the 3-pulse case the door moves for roughly half a second in the wrong direction: that is unavoidable with step-by-step logic.

## Known limitations

- The direction of the last movement is an **estimate**. If the board reverses by itself (obstacle) or a command arrives while the ESP32 is off, the first command after a mid-travel stop may go the wrong way. It re-synchronises at the next movement.
- Obstacle detection is up to the board. With the encoder disabled (DIP 8 off, as in the reference installation) it relies on the mechanical clutch (RCM). **Test it** before enabling remote closing, and add photocells and a camera if you close the door without seeing it.
- The START input is a 5 V / ~0.5 mA logic input. A relay with standard contacts may become unreliable at such low currents over time; see [docs/wiring.md](docs/wiring.md#relay-module).
- Built and running on **one installation** (K892M, SW 3.10, two motors, all DIP switches off, ESP32 DevKit v1 with 30 pins). Other board revisions or settings are untested.

## Compatibility

The K892M installation guide mentions earlier models (K595M, K696M, K797M, K898M) that may use different terminals for the limit switches. They are **not** covered or tested here.

## Contributing

Issues and pull requests are welcome, especially measurements and test reports from other K892M installations and related TAU boards. Please include the board model, software version, DIP switch settings and what you measured.

## Disclaimer

This is an independent community project. It is **not affiliated with, endorsed by or supported by [TAU S.r.l. (TAU Moving Life)](https://tauitalia.com/)**. *TAU*, *TAU Moving Life* and *K892M* are used only to identify the compatible product; all trademarks belong to their owners. Modifying an automation may affect its warranty and its compliance with safety standards. The authors accept no liability for damage or injury.

## License

[MIT](LICENSE)
