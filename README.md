
# 32-bit AMBA APB Master — RTL-to-GDSII Flow

Complete RTL design, functional verification, and physical design (RTL-to-GDSII) implementation of a **32-bit AMBA APB (Advanced Peripheral Bus) Master** controller.

---

## Overview
The APB Master initiates read and write bus transfers toward APB peripherals using a deterministic 3-state Finite State Machine (**IDLE → SETUP → ACCESS**), managing `PADDR`, `PSEL`, `PENABLE`, `PWRITE`, `PWDATA`, `PRDATA`, `PREADY`, and `PSLVERR` handshakes—including support for peripheral wait-states.

### Repository Contents
- `apb_master_rtl_to_gdsii.v` — Synthesizable 32-bit AMBA APB Master Verilog RTL
- `tb_apb_master_rtl_to_gdsii.v` — Self-checking testbench with behavioral slave & wait-state modeling
- `waveform.png` — Functional simulation waveform
- `floorplan.png` — Floorplanning stage layout
- `placement.png` — Standard-cell placement stage layout
- `cts.png` — Clock Tree Synthesis (CTS) layout
- `routing.png` — Post-route physical layout

---

## Live Functional Simulation
- **EDA Playground:** [Run 32-bit AMBA APB Master Simulation]

https://edaplayground.com/x/gned

---

## Verification & Physical Design Flow Visuals

### 1. Functional Simulation Waveform
![Functional Waveform](waveform.png)

### 2. Floorplanning
![Floorplan](floorplan.png)

### 3. Placement
![Placement](placement.png)

### 4. Clock Tree Synthesis (CTS)
![Clock Tree Synthesis](cts.png)

### 5. Routing
![Routing](routing.png)

---

## Key Design Highlights
- **Protocol Compliance:** Clean two-phase APB transfer protocol (`SETUP` followed by `ACCESS` with `PENABLE` assertion).
- **Wait-State Handling:** Holds address, control, and write data steady when `PREADY = 0` until the peripheral completes the transaction.
- **End-to-End ASIC Flow:** Verified functionally via simulation and taken through Floorplan, Placement, CTS, and Routing stages.
-
## Key Design Highlights
- **Protocol Compliance:** Clean two-phase APB transfer protocol (`SETUP` followed by `ACCESS` with `PENABLE` assertion).
- **Wait-State Handling:** Holds address, control, and write data steady when `PREADY = 0` until the peripheral completes the transaction.
- **End-to-End ASIC Flow:** Verified functionally via simulation and taken through Floorplan, Placement, CTS, and Routing stages.
