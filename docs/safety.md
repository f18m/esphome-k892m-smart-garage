# Safety

This project connects a microcontroller to a **230 V mains-powered automatic door**. A mistake can cause electric shock, fire, damage, or injury from a moving door.

## Before you start

- Only attempt this if you are **qualified to work on mains installations**. Local law may require a qualified installer for work on automatic doors.
- **Disconnect the mains** before touching terminals 1-6, 19-24 or the 5 V supply input. Verify with a meter.
- Keep 230 V wiring physically separated from low-voltage wiring, in separate or partitioned enclosures. Do not touch the high-voltage area of the AC Detection Module when it is powered.
- Use ferrules and properly rated connectors on terminals that carry motor current (19-24).
- Fuse the mains tap for the 5 V supply (1 A in the reference build).

## Keep the board's safety functions intact

- Never bypass or modify the STOP input, the safety edge or photocell inputs (terminals 14-17).
- The ESP32 presses START exactly like the wall button. All safety functions (clutch, safety edge, photocells) remain with the board.
- **Test the obstacle response** of the door after installation, from the app and from the wall button, and re-test whenever you change the board settings.
- With the encoder disabled (DIP 8 off) obstacle detection relies on the mechanical clutch only.

## Remote closing

Closing a door you cannot see is dangerous. Before enabling it:

- Install **photocells** (terminals 14-15) and a **safety edge** where the standard requires them (see EN 12453 / EN 12445).
- Add a **camera** covering the door.
- Keep **automatic closing** (DIP 1) off.
- Consider restricting who and what can close the door from Home Assistant.

## Fail-safe behaviour (verify it)

- The relay must be **off at boot**. Test by rebooting the ESP32 several times.
- Commands are 0.5 s pulses; a Wi-Fi drop must not start the door. Test it.
- The 3-pulse sequence used when stopped mid-travel makes the door move briefly in the wrong direction. Keep the area clear when operating remotely.

## Disclaimer

This is an independent community project, not affiliated with [TAU S.r.l. (TAU Moving Life)](https://tauitalia.com/). It has not been certified against EN 12453 / EN 12445 or any other standard. Modifications may affect the warranty and the compliance of your installation. You are responsible for your installation; the authors accept no liability.
