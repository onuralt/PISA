<p align="center">
  <img src="docs/header-001.png" alt="PISA — Primitive Instruction Set Architecture" width="720"/>
</p>

#
<p align="center">
  <a href="#"> <img src="https://img.shields.io/badge/HDL-VHDL-5D2B90?logo=v&logoColor=white" alt="VHDL"/> </a>
  <a href="#"> <img src="https://img.shields.io/badge/FPGA-Altera%20Cyclone%20II-0E83CD" alt="Cyclone II"/> </a>
  <a href="#"> <img src="https://img.shields.io/badge/Tools-Quartus%20II%20%7C%20ModelSim-3E8EDE" alt="Tools"/> </a>
  <a href="#"> <img src="https://img.shields.io/badge/Project-PISA-blueviolet" alt="PISA"/> </a>
</p>

# PISA (Primitive Instruction Set Architecture) — Quartus Project

This project reconstructs the PISA datapath, controller, and a Python assembler from the documentation PDF and packages them in a clean Quartus-friendly structure.

Project layout:
- `src/`: synthesizable VHDL (datapath, ALU, RF, controller, memories, muxes…)
- `sim/`: testbench and ModelSim script
- `mem/`: memory initialization files (`result.mif`, `data.mif`)
- `constraints/`: SDC timing constraints
- `pins/`: DE2‑70 pin template (`de2_70_template.qsf`)
- `docs/`: PISA documentation PDF
- Root: `pisa.qpf`, `pisa.qsf`, assembler and sources

Assembler:
- Script: `PISA_Assembler.py` (clean implementation)
- LUT: `instruction_set.txt` (TSV, editable for opcodes/modes)
- Source: `assembly_code.src` (example program)
- Output: `mem/result.mif`

Usage:
- Assemble (batch): `python3 PISA_Assembler.py 1`
- Assemble (interactive): `python3 PISA_Assembler.py 0`
- Simulate (ModelSim/Questa): `vsim -do sim/sim.do`
- Quartus: open `pisa.qpf`, top entity is `TOP`, device Cyclone II EP2C70F896C6

Notes:
- Instruction memory initializes from `mem/result.mif` (assembler output).
- Data memory initializes from `mem/data.mif` (default provided; customize as needed).
- The controller (`src/DIV.vhd`) drives the datapath to execute instructions.
- TOP debug ports: `DBG_DMEM_WREN`, `DBG_DMEM_ADDR`, `DBG_DMEM_DIN` expose data-memory writes for on-hardware probing or simulation checks.

Pin assignments (DE2-70):
- Uses virtual pins by default. To target hardware, edit `pins/de2_70_template.qsf`:
  - Replace `PIN_<FILL>` with real pins from the DE2-70 manual for `CLK`, `RST`, and optional `DBG_*` signals.
  - Copy the filled lines into `pisa.qsf` and remove the corresponding `VIRTUAL_PIN` entries.
  - IO standard is set to `3.3-V LVTTL` (typical for DE2-70).

Timing constraints:
- `constraints/pisa.sdc` defines a 50 MHz clock on `CLK` and basic I/O delays. Adjust as needed.

Quick architecture glance (Mermaid):

```mermaid
flowchart LR
  RF[Register File] -->|A,B| ALU
  AREG[A Register] --> ALU
  QREG[Q Register] --> ALU
  EXT[EXT: Sign/Zero Extend] --> ALU
  ALU -->|Result| WB[Writeback Mux]
  SHF[SHLSHA] --> WB
  DMEM[Data Memory] -->|DOUT| WB
  WB --> RF
  RF --> QREG
  RF --> AREG
  PC[Program Counter] --> IMEM[Instruction Memory]
  IMEM --> CTRL[Controller]
  CTRL -->|Control Signals| RF
  CTRL --> AREG
  CTRL --> QREG
  CTRL --> ALU
  CTRL --> SHF
  CTRL --> PC
  CTRL --> DMEM
```
