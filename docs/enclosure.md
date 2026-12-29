# 3D-printed enclosure

A parametric OpenSCAD model for a partitioned enclosure that houses all boards and the 230 V → 5 V power supply while separating the mains side from the low-voltage side:

- **OpenSCAD model:** [`3d-printed-case/k892m-smart-garage-enclosure.scad`](../3d-printed-case/k892m-smart-garage-enclosure.scad) (version `v9`, units in mm)

> [!WARNING]
> Always keep 230 V mains wiring physically separated from low-voltage wiring and follow [safety.md](safety.md). When using a 3D-printed enclosure with mains voltage, choose an appropriate insulating, heat-resistant filament and add proper cable glands or strain relief on the floor holes.

## Renderings

### OpenSCAD screenshots

Direct screenshots from OpenSCAD showing the printable parts and the labeled internal layout:

- **`view = "print"`** — base alongside the flipped lid, with embossed floor labels, PCB outlines, standoffs, divider pass-through holes, and the `220V` warning mark:

![OpenSCAD print view of base and lid](images/openscad-1.png)

- **`view = "layout"`** — ghosted base, grey divider wall, and labeled color-coded component blocks (`ESP32 DevKit`, `motor control relay`, `Limit switch perfboard`, `5V` / `3.3V` terminal blocks, `AC Detection Module`, and `MeanWell`):

![OpenSCAD layout view with labeled component blocks](images/openscad-2.png)

### Shaded 3D renders

Additional views rendered from the exported OpenSCAD STL geometry (`base.stl` + component layout blocks):

#### Top-down floor layout (base)

Shows the internal divider wall, floor cable holes, embossed guide labels, PCB outlines, standoffs, and the `220V` warning mark on the mains side.

![Enclosure base top-down layout](images/enclosure-layout.png)

#### Assembled layout with component blocks

Shows the low-voltage compartment on the left and the 230 V compartment on the right, separated by the divider wall with three wire pass-through holes (corresponding to `view = "assembled"` with `show_pcb = true`; lid omitted for clarity).

![Enclosure assembled isometric view](images/enclosure-assembled.png)

Color key for the component blocks:

| Color | Component | Compartment |
|-------|-----------|-------------|
| Violet | ESP32 DevKit (35 mm tall standoffs for connectors underneath) | Low voltage |
| Light blue | Limit switch perfboard | Low voltage |
| Orange | Motor control relay module | Low voltage (front side) |
| Green | `5V` and `3.3V` terminal blocks (15 × 15 mm) | Low voltage |
| Salmon | AC Detection Module | 230 V |
| Red | Mean Well 230 V → 5 V power supply | 230 V (side-mounted) |

## Key dimensions and features

| Feature | Value |
|---------|-------|
| Outer dimensions (L × W × H) | 240 × 100 × 75 mm (lid included) |
| Wall / floor / lid thickness | 2.5 mm / 3 mm / 3 mm |
| Vertical corner radius | 4 mm |
| 230 V divider wall | At X = 136 mm, 2.5 mm thick |
| Divider pass-through holes | 3 × Ø 8 mm (at Y = 25, 50, 75 mm; Z = 25 mm) |
| Floor cable holes | 4 × Ø 14 mm (2 low-voltage, 2 mains) |
| Lid screws | 4 × M3 countersunk flat-head self-tapping (`d_boss_hole = 2.6 mm`, `d_clearance = 3.4 mm`, `d_head = 6.4 mm`) |
| PCB standoff holes | `d_pcb_hole = 2.6 mm` (M3; set to `2.1` for M2.5) |
| Mean Well side mount | 2 × M3 countersunk holes, 39 mm spacing along Y at Z = 35 mm |

## Mounting layout

All coordinates are measured from the outer corner of the box `(0, 0)`.

| Item | Center (X, Y) | Hole spacing (X × Y) | Standoff height |
|------|---------------|----------------------|-----------------|
| AC Detection Module | (170, 50) mm | 39 × 67 mm | 8 mm |
| Limit switch perfboard | (66, 67) mm | 24 × 34 mm | 8 mm |
| Motor control relay | (47, 25) mm | 66 × 13 mm | 8 mm |
| ESP32 DevKit | (32, 67) mm | 23 × 47 mm | 35 mm |
| Terminal block `5V` | (102, 70) mm | 1 × central M3 | 8 mm |
| Terminal block `3.3V` | (102, 30) mm | 1 × central M3 | 8 mm |

The Mean Well supply placeholder assumes `28 × 75 × 45 mm` mounted on the right short wall (`psu_side = "right"`, bottom face at `psu_z = 18 mm`). Adjust the parameters at the top of the `.scad` file if your boards or power supply differ.

## OpenSCAD views and STL export

Set the `view` parameter in the `.scad` file (or pass `-D 'view="..."'` on the CLI):

| `view` value | What it renders |
|--------------|-----------------|
| `"print"` *(default)* | Base plus the lid flipped flat for printing |
| `"assembled"` | Base, ghosted lid, and component blocks (toggle with `show_pcb`) |
| `"base"` | Base only |
| `"lid"` | Lid flipped flat for printing |
| `"layout"` | Component blocks and divider over a ghosted base |

To export the printable base + lid to STL from the command line:

```bash
openscad -o k892m-enclosure-print.stl -D 'view="print"' 3d-printed-case/k892m-smart-garage-enclosure.scad
```

Console warnings are printed automatically if any adjusted component block collides with a wall, the lid, a screw boss, the divider wall, or another component.


## Labelling of the enclosure

Since most likely your Smart Garage controller will
stay around for a lot of time (many years hopefully), I suggest to provide 
some documentation reference for that.
A simple approach is to print a QR code pointing at this page.

Here you can find a QR code I produced with the optimal [miniQR code generator](https://mini-qr-code-generator.vercel.app/):

<img title="Programmer" alt="Programmer" src="images/qr-code.png">

