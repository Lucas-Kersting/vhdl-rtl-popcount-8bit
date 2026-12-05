# 8-Bit Population Count (Hamming Weight) Accelerator — VHDL RTL

Hardware accelerator designed in **VHDL** to compute the **Population Count** (Hamming Weight — number of `'1'` bits) of an 8-bit input vector (`i_X[7:0]`). The architecture follows the **Register-Transfer Level (RTL)** design methodology (Control Unit + Datapath separation), synthesized and verified on an **Intel Cyclone V FPGA (`5CSEMA5F31C6` / Terasic DE1-SoC)**.

---

## Architecture Overview

The system is partitioned into two hierarchical blocks instantiated inside `popcount_top`:

* **Control Unit (`popcount_control`):** An 8-state Finite State Machine (`s_S0` to `s_S7`) with asynchronous active-high reset (`i_RST`) that manages the `i_GO` / `o_RDY` handshake protocol and drives the datapath control signals (`o_X_SEL`, `o_X_ENA`, `o_CONT_SEL`, `o_CONT_ENA`, `o_D_LD`).
* **Datapath (`popcount_datapath`):** Modular structural block composed of 8 dedicated hardware components that shift the input word right bit-by-bit, inspect the least significant bit (`o_X_LSB`), check for zero termination (`o_X_EQ_0`), and increment a 4-bit accumulator (`o_D[3:0]`).

### Interface Signals

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `i_CLK` | Input | 1-bit | System clock (50 MHz on DE1-SoC) |
| `i_RST` | Input | 1-bit | Asynchronous active-high reset (`'1'` resets FSM and registers) |
| `i_GO` | Input | 1-bit | Start execution trigger (`'1'` initiates bit counting) |
| `i_X` | Input | 8-bit | Input data byte to evaluate |
| `o_D` | Output | 4-bit | Computed count of `'1'` bits (`0` to `8`) |
| `o_RDY` | Output | 1-bit | Handshake status flag (`'1'` when idle/completed, `'0'` while busy) |

---

## Repository Structure

* `src/` — 11 modular VHDL design files (`popcount_top.vhd`, `popcount_control.vhd`, `popcount_datapath.vhd`, `mux2x1_8bits.vhd`, `reg_8bit.vhd`, `shifter_8bit.vhd`, `compEq_8bit.vhd`, `lsb_1bit.vhd`, `adder_inc_4bit.vhd`, `mux2x1_4bit.vhd`, `reg_4bit.vhd`)
* `tb/` — Self-checking testbench (`testbench.vhd`) with automated assertions
* `docs/` — Quartus Prime RTL Viewer (`rtl_viewer.png`, `rtl_datapath.png`, `rtl_control.png`), State Machine Viewer (`fsm_viewer.png`, `fsm_table.png`), and ModelSim waveform (`waveform_modelsim.png`)

---

## Synthesis & Resource Utilization

Synthesized in **Intel Quartus Prime 20.1 Lite Edition** targeting the **Cyclone V `5CSEMA5F31C6`** device with zero errors and zero inferred latches:

* **Total Logic Cells:** 27
* **Total Registers (Flip-Flops):** 24 (`8` input shift register + `4` counter register + `4` output register + `8` one-hot FSM state flip-flops)
* **I/O Pins Used:** 16 (`11` inputs, `5` outputs)

### Quartus Netlist & State Machine Views

#### Top-Level RTL Interconnection (`popcount_top`)
![Top-Level RTL Viewer](docs/rtl_viewer.png)

#### Datapath & Control Unit Internals
![Datapath RTL](docs/rtl_datapath.png)
![Control Unit RTL](docs/rtl_control.png)

#### Finite State Machine (`s_S0` – `s_S7`)
![State Machine Diagram](docs/fsm_viewer.png)
![State Transition Table](docs/fsm_table.png)

---

## Functional Verification (ModelSim)

The self-checking testbench (`tb/testbench.vhd`) validates reset behavior, edge-triggered state transitions, handshake synchronization (`i_GO` / `o_RDY`), and automated `assert` checks across multiple test vectors:

1. **Test Vector 1 (`i_X = 10110110` / `0xB6`):** Counts 5 high bits and outputs `o_D = 0101` (`5`).
2. **Test Vector 2 (`i_X = 01101010` / `0x6A`):** Holds the previous result during computation, updates to `o_D = 0100` (`4`) upon completion, and asserts `o_RDY = '1'` once `i_GO` returns low.

![ModelSim Simulation Waveform](docs/waveform_modelsim.png)

### How to Run Simulation (ModelSim)

Open ModelSim in the repository root and run the following commands in the **Transcript** console:

```tcl
vlib work
vcom -2008 src/mux2x1_8bits.vhd src/reg_8bit.vhd src/shifter_8bit.vhd src/compEq_8bit.vhd src/lsb_1bit.vhd src/adder_inc_4bit.vhd src/mux2x1_4bit.vhd src/reg_4bit.vhd src/popcount_datapath.vhd src/popcount_control.vhd src/popcount_top.vhd tb/testbench.vhd
vsim testbench
add wave *
run 90ns
