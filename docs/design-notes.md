# Design notes

Decisions made while building this, including the things that did **not** work.

## Principles

- The ESP32 **observes** the board and **presses START**. It never touches the board's safety circuits (STOP, safety edge/photocells), and unplugging it restores the original behaviour.
- Everything that reaches an ESP32 pin must be 3.3 V logic from an isolated or high-impedance source.
- Fail safe: the relay is forced off at boot, commands are timed pulses, and a connection loss cannot start the door.

## Why not the flashing-light output

Terminals 5-6 (flashing light, 230 V) looked like a natural "motor running" signal, since the light only flashes during a manoeuvre. In practice:

- With only the detection module connected, the terminals read **230 V at rest**. The same happened with a sub-1 W LED panel light in parallel.
- Only a load of several watts (a 42 W incandescent lamp) brought the voltage down at rest. The installation guide specifies a **maximum of 20 W** on that output.
- Likely cause: a small leakage current through the switching circuit across the open output. It looks like mains voltage to a high-impedance input, but collapses under a real load. LED lamps behave worse than resistive loads.

Conclusion: not reliable without a large load. Sensing the **motor terminals** works with no extra load.

## Why motor voltage and not the encoder or a current clamp

- The encoder connector is unplugged, and the goal is to wire it back to the board in the future (DIP 8), so it is left alone.
- The AC Detection Module on a motor winding is a single cheap module, isolated, needs no calibration and gives a clean on/off signal.

### Plan B: current clamp

If the voltage signal is unreliable on your installation, a split-core clamp such as the **SCT-013-015** (15 A → 1 V, 3.5 mm jack) around the single wire to terminal 20 (motor 1 common) also detects the motor. You need a mid-scale (1.65 V) bias network on the ESP32 input (2 × 10 kΩ divider from 3.3 V to GND, 10 µF capacitor to GND, jack sleeve to the midpoint, tip to GPIO34), the ESPHome `adc` and `ct_clamp` sensors, and a threshold calibrated on site. High-range clamps (for example 120 A) give too little signal for a motor drawing 1-2 A.

## Why tap the limit switches and not use a reed switch

The M5 limit switches are already there and give three distinct states. A reed switch + magnet on the door is a fine alternative that does not touch the board at all; it only gives *closed / not closed* unless you add a second one. One report on the Home Assistant forum describes a controller missing a limit-switch activation after an ESP32 was wired in parallel with it, so keep the taps high-impedance (the 100 k + 200 k dividers) and test thoroughly.

## Why a power supply of its own

The 24 V AC auxiliary output is fused at 500 mA and is meant for photocells and safety devices. Loading it with an ESP32 (and its reboots) could affect those.

## START input: relay, transistor or optocoupler

The START input is a 5 V logic input with a 10 kΩ pull-up, so it can be pulled low by a transistor or a dry contact. A relay module with a dry contact was chosen because it needs no ground reference and is easy to buy. A bare ESP32 pin should **not** be connected directly: with the pin released, the input is pulled up to 5 V, which exceeds the ESP32 absolute maximum.

## Other off-the-shelf options

| Option | Command | Open/closed | Motor running | Firmware |
|--------|---------|-------------|---------------|----------|
| Tuya Wi-Fi garage controllers | Yes | Yes (reed) | No | Closed, cloud |
| Shelly Plus i4 + Shelly Plus 1 | Yes | With an added reed | Yes (mains input in parallel with the motor) | Ready-made, local |
| Shelly 1 relay + ESP32 sensors | Yes | Yes | Yes | ESPHome + Shelly; mains-powered (not specified for 24 V AC) |
| ESP32 board with relay and opto-isolated inputs | Yes | Yes | Yes | ESPHome |
| **This project** | Yes | Yes | Yes | ESPHome |

## Similar projects

| Project | Why it is interesting |
|---------|----------------------|
| [Konnected ESPHome](https://github.com/konnected-io/konnected-esphome) | Open-source garage door kit (ESP32-S3), cover entity |
| [OpenGarage-ESPHome](https://github.com/OpenGarage/OpenGarage-ESPHome/releases) | ESPHome firmware for OpenGarage, dry-contact control |
| [ESPHome Gate Controller](https://github.com/ChristopherGriffin/esphome-gate-controller) | State machine, limit switches, current sensing |
| [Sommer smart gate opener with ESPHome](https://community.home-assistant.io/t/sommer-smart-gate-opener-with-esphome/460659) | Discussion on sensing open / moving / closed |
| [ESPHome SupraMatic](https://github.com/julianpas/esphome-supramatic/) | Interface with the manufacturer's expansion board (Hörmann) |
| [Pico W garage door sensor](https://github.com/geerlingguy/pico-w-garage-door-sensor) | Minimal reed-based state sensor |
| [State-aware garage door (HA forum)](https://community.home-assistant.io/t/state-aware-garage-door/330620?page=4) | Pitfalls of paralleling an ESP with a controller's switches |

## Possible future work

- Wire the motor encoder back to the K892M (DIP 8 and DIP 4 on, learn the travel) for proper obstacle detection. Re-test forces per EN 12445.
- Drive the board's STOP input (M17) with a second relay: after a STOP the manual says the next START always opens, which would make direction control deterministic.
- Photocells on terminals 14-15 and a camera for remote closing.
