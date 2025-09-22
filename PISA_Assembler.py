#!/usr/bin/env python3
"""
PISA Assembler (clean implementation)

- Supports interactive mode and batch mode.
  - Interactive: prompts for single instruction lines and prints machine code.
  - Batch: reads 'assembly_code.src', supports labels for branches and 'skip',
           writes 'result.mif'.

Instruction encoding (16-bit):
- R: 5b opcode | 3b src1 | 3b src2 | 3b dest | 2b funct
- Q: 5b opcode | 3b src1 | 3b src2 | 4b quant | 1b mode
- S: 5b opcode | 10b address

Requires 'instruction_set.txt' TSV with columns:
  name\topcode\tdiv\tfunction\tmode
Where:
  - div in {R,Q,S}
  - function is 2-bit string for R, or '-' for non-R
  - mode is default mode bit for Q (used when not provided/derived), '-' otherwise
"""
from __future__ import annotations
import sys
import re
from dataclasses import dataclass
from pathlib import Path

REG_RE = re.compile(r"^\$r([0-7])$")

@dataclass
class Operands:
    src1: str
    src2: str
    dest: str
    quant: str
    saddr: str
    op: str
    funct: str
    mode: str
    div: str

@dataclass
class InstrInfo:
    op: str
    funct: str
    mode: str
    div: str

def load_lut(path: Path) -> dict:
    lut = {}
    for ln in path.read_text(encoding='utf-8').splitlines():
        ln = ln.strip()
        if not ln or ln.startswith('#'):
            continue
        parts = [p.strip() for p in ln.split('\t')]
        if len(parts) < 5:
            raise ValueError(f"Bad instruction_set.txt line: {ln}")
        name, opcode, div, funct, mode = parts[:5]
        lut[name.lower()] = InstrInfo(opcode, funct if funct != '-' else 'NON', mode if mode != '-' else 'NON', div)
    return lut

def reg3(reg: str) -> str:
    m = REG_RE.match(reg)
    if not m:
        raise ValueError(f"Bad register: {reg}")
    return f"{int(m.group(1)):03b}"

def read_assm_line(assm: str, lut: dict) -> Operands:
    assm = assm.strip()
    if not assm:
        raise ValueError('Empty line')
    # Strip comments starting with ';' or '#'
    for c in (';', '#'):
        if c in assm:
            assm = assm.split(c, 1)[0].strip()
    if not assm:
        raise ValueError('Empty line')

    # Parentheses addressing: load $r1, 1($r3) -> ['load', '$r1', '$r3', '1']
    assm = assm.replace(',', '')
    if '(' in assm:
        assm = assm.replace('(', ' ').replace(')', '')
        parts = assm.split()
        # swap so: [instr, r1, r3, 1]
        parts[2], parts[3] = parts[3], parts[2]
    else:
        parts = assm.split()

    mnem = parts[0].lower()
    if mnem not in lut:
        raise ValueError(f"Unknown instruction: {mnem}")
    info: InstrInfo = lut[mnem]

    if info.div == 'R':
        if len(parts) == 1:  # nop
            return Operands('$r0', '$r0', '$r0', 'NON', 'NON', info.op, info.funct, 'NON', info.div)
        if len(parts) == 3:  # not: not $r1, $r2 => dest, src1
            return Operands(parts[2], '$r0', parts[1], 'NON', 'NON', info.op, info.funct, 'NON', info.div)
        # e.g., add $r1, $r2, $r3 -> dest, src1, src2
        return Operands(parts[2], parts[3], parts[1], 'NON', 'NON', info.op, info.funct, 'NON', info.div)

    if info.div == 'Q':
        # Modes:
        # - Some take explicit mode (e.g., shl, addq) -> 5 args
        # - Branches derive mode later (we use info.mode as default placeholder)
        if len(parts) == 5:
            quant = int(parts[3], 0)
            if quant < 0 or quant > 15:
                raise ValueError('Quantity must be 0..15')
            return Operands(parts[1], parts[2], 'NON', f"{quant:04b}", 'NON', info.op, info.funct, parts[4], info.div)
        else:
            # mode will be provided during label pass for branches
            quant = int(parts[3], 0)
            if quant < 0 or quant > 15:
                raise ValueError('Quantity must be 0..15')
            return Operands(parts[1], parts[2], 'NON', f"{quant:04b}", 'NON', info.op, info.funct, info.mode, info.div)

    if info.div == 'S':
        # skip LABEL   or   sk 0x123
        return Operands('NON', 'NON', 'NON', 'NON', parts[1], info.op, info.funct, 'NON', info.div)

    raise ValueError(f"Unknown division: {info.div}")

def encode_operands(oprd: Operands) -> str:
    if oprd.div == 'R':
        return oprd.op + reg3(oprd.src1) + reg3(oprd.src2) + reg3(oprd.dest) + oprd.funct
    if oprd.div == 'Q':
        return oprd.op + reg3(oprd.src1) + reg3(oprd.src2) + oprd.quant + (oprd.mode if oprd.mode in ('0','1','d') else '0')
    if oprd.div == 'S':
        # saddr may be hex address string like 0x1A
        addr = int(oprd.saddr, 0)
        if addr < 0 or addr > 0x3FF:
            raise ValueError('Skip address must be 10-bit (0..0x3FF)')
        return oprd.op + f"{addr:010b}"
    raise ValueError('Bad division')

def interactive(lut: dict) -> None:
    while True:
        try:
            line = input('Type Assembly code:\n').strip()
        except EOFError:
            break
        if not line:
            continue
        try:
            oprd = read_assm_line(line, lut)
            mc = encode_operands(oprd)
            print('Machine code: 0x' + f"{int(mc,2):04X}")
        except Exception as e:
            print('ERROR:', e)
        again = input('Do you want to continue (y/n)\n').strip().lower()
        if again == 'n':
            break

def assemble_batch(lut: dict, src_path=Path('assembly_code.src')) -> None:
    src = src_path.read_text(encoding='utf-8')
    # First pass: collect labels and PCs
    pc = 0
    labels = {}
    lines = []
    for raw in src.splitlines():
        line = raw.strip()
        # Skip full-line comments
        if not line or line.startswith(';') or line.startswith('#'):
            continue
        if ':' in line:
            label, rest = line.split(':', 1)
            labels[label.strip()] = pc
            line = rest.strip()
            if not line:
                continue
        lines.append((pc, line))
        pc += 1

    # Resolve branch/sk labels into immediates and compute branch mode signs
    resolved = []
    for pc, line in lines:
        if not line:
            continue
        # Branch forms: beq $r1, $r2, LABEL  -> convert to: beq $r1, $r2, <imm>
        parts = line.replace(',', '').split()
        if not parts or parts[0].startswith(';') or parts[0].startswith('#'):
            continue
        mnem = parts[0].lower()
        if mnem.startswith('b') and len(parts) >= 4:
            lab = parts[3]
            if lab in labels:
                target = labels[lab]
            else:
                try:
                    target = int(lab, 0)
                except ValueError:
                    raise ValueError(f"Unknown branch label: {lab}")
            diff = target - pc - 1
            mode_bit = '0' if diff >= 0 else '1'
            imm = abs(diff) & 0xF
            parts = [parts[0], parts[1], parts[2], str(imm), mode_bit]
            line = ' '.join(parts)
        elif mnem in ('sk', 'skip') and len(parts) >= 2:
            lab = parts[1]
            if lab in labels:
                target = labels[lab]
                parts = [parts[0], hex(target)]
                line = ' '.join(parts)
        resolved.append(line)

    # Second pass: encode and write MIF
    out = []
    pc = 0
    for line in resolved:
        # Skip empty or comment-only lines
        stripped = line.split(';',1)[0].split('#',1)[0].strip()
        if not stripped:
            continue
        oprd = read_assm_line(stripped, lut)
        mc = encode_operands(oprd)
        out.append((pc, mc))
        pc += 1

    # ensure mem directory exists
    import os
    os.makedirs('mem', exist_ok=True)
    with open('mem/result.mif', 'w', encoding='utf-8') as hx:
        hx.write('DEPTH = 1024; % Memory depth and width are required %\n'
                 '% DEPTH is the number of addresses %\n'
                 'WIDTH = 16; % WIDTH is the number of bits of data per word %\n'
                 '% DEPTH and WIDTH should be entered as decimal numbers %\n'
                 'ADDRESS_RADIX = HEX; % Address and value radixes are required %\n'
                 'DATA_RADIX = HEX; % Enter BIN, DEC, HEX, OCT, or UNS; unless %\n'
                 '% otherwise specified, radixes = HEX %\n'
                 'CONTENT\nBEGIN\n')
        for addr, bits in out:
            hx.write(f"{addr:03X} : {int(bits,2):04X};\n")
        hx.write('END;\n')
    print('DONE: Machine code written to result.mif')

def main(argv=None):
    argv = argv or sys.argv[1:]
    lut = load_lut(Path('instruction_set.txt'))
    mode = None
    if argv:
        mode = argv[0]
    if not mode:
        mode = input('Select mode: 0 for interactive, 1 for batch\n').strip()
    if mode == '0':
        interactive(lut)
    elif mode == '1':
        assemble_batch(lut)
    else:
        print('Unknown mode. Use 0 (interactive) or 1 (batch).')

if __name__ == '__main__':
    main()
