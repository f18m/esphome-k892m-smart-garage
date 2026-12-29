# Commissioning

> [!WARNING]
> Mains disconnected for every wiring step. Have a person present for every test that moves the door.

## 1. Measurements before wiring anything

With the board powered and a multimeter:

- [ ] **Limit switch levels (M5, relative to pin 3):** closed, mid-travel and open. This project expects `5 V = limit reached`, `0 V` otherwise. If you read another voltage, redo the divider calculation.
- [ ] **Isolation:** with the board unpowered, measure resistance between M5 pin 3 and mains neutral/earth. There must be no continuity (the ESP32 ground is tied to this pin).
- [ ] **START input:** M16-M18 reads about 5 V; a brief (~0.5 s) contact between the two behaves like the START/STOP button.
- [ ] **Motor voltage on the terminals where the AC Detection Module goes (23-24 in the reference build):** 0 V when idle, and, while moving, a value **below the module's rated input**. In the reference build it was about 160 V AC in both directions.

## 2. Bench tests (ESP32 not yet connected to the board)

- [ ] ESP32 powered from its own supply, flashed and visible in Home Assistant.
- [ ] Relay module tested on the bench with no board connected: it clicks for 0.5 s when you press **Door pulse**, with the right polarity.
- [ ] **Reboot test:** the relay does not click while the ESP32 boots or resets.
- [ ] AC Detection Module output measured at 3.3 V supply with the mains input disconnected: output high at rest.

## 3. Installation checklist

1. [ ] Limit switches connected (with ground on pin 3): *Closed limit switch* / *Open limit switch* follow the measured values.
2. [ ] The board's own indicators for the limit switches behave as before. **Unplugging the ESP32 restores the original behaviour of the board.**
3. [ ] AC Detection Module on the motor terminals: *Door moving* is **off** when idle.
4. [ ] During a manoeuvre *Door moving* stays **on for the whole travel**, in both directions, without gaps. If it drops mid-travel increase `motor_off_delay` (for example to 500 ms).
5. [ ] When the manoeuvre ends, *Door moving* turns off within about half a second.
6. [ ] Full open + close cycle: *Door state* shows Closed, Opening, Open, Closing, Closed.
7. [ ] Stop mid-travel, then **Open** and **Close**: check that the door goes in the requested direction in all cases (see the pulse table in the [README](../README.md#how-direction-is-handled)).
8. [ ] Relay contact on M16-M18: command with the door area clear and a person present.
9. [ ] **Safety tests** from the app: obstacle, clutch (RCM) force, photocells if installed.
10. [ ] Reboot the ESP32 and drop the Wi-Fi: **the door must not move**.
11. [ ] Unplug the ESP32: the board still works normally with the wall button and remotes.

## Troubleshooting

| Symptom | Likely cause | What to do |
|---------|--------------|------------|
| *Door moving* always on, or always off | Wrong `inverted` or `mode` for the AC Detection Module output | Measure OUT at rest with the 3.3 V supply: if it is floating, use `INPUT_PULLUP` |
| *Door moving* flickers during a manoeuvre | `motor_off_delay` too short | Increase to 500 ms or more |
| Limit switch sensors always on/off | Wrong `inverted`, or divider/ground missing | Check 3.3 V at the GPIO when the limit is reached; check the ground link |
| Relay clicks at boot | Wrong trigger polarity, or the wrong jumper on the module | Set `inverted` on the relay switch, check the jumper (H/L) |
| Commands sometimes missed | Relay contact unreliable at 5 V / 0.5 mA | Use a small-signal relay or the transistor alternative |
| Door goes the wrong way after a stop | Last direction estimate wrong (obstacle reversal, ESP32 off during a move) | Next movement re-synchronises it; see Known limitations |
| Wrong state right at the limit | Limit and motor filters out of step | Increase `delayed_on_off` of the limit sensors slightly |
