#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.
"""
Self-contained generator for Microsoft MASM (msvc/selene_amd64.asm) and
ARMASM64 (msvc/selene_arm64.asm) assembly files directly from the C
repository's GNU GAS (selene_amd64.S and selene_arm64.S) sources.
"""

from __future__ import annotations

from pathlib import Path
import re
import sys

C_REPO = Path(__file__).resolve().parent.parent

MASM_MNEMONIC_MAP = {
    "movabsq": "mov",
    "movl": "mov",
    "movw": "mov",
    "movb": "mov",
    "movzbl": "movzx",
    "movzbq": "movzx",
    "movzwl": "movzx",
    "movzwq": "movzx",
    "movsbl": "movsx",
    "movsbq": "movsx",
    "movswl": "movsx",
    "movswq": "movsx",
    "movslq": "movsxd",
    "xorq": "xor",
    "xorl": "xor",
    "xorw": "xor",
    "xorb": "xor",
    "addq": "add",
    "addl": "add",
    "addw": "add",
    "addb": "add",
    "subq": "sub",
    "subl": "sub",
    "subw": "sub",
    "subb": "sub",
    "cmpq": "cmp",
    "cmpl": "cmp",
    "cmpw": "cmp",
    "cmpb": "cmp",
    "sbbq": "sbb",
    "sbbl": "sbb",
    "adcq": "adc",
    "adcl": "adc",
    "imulq": "imul",
    "imull": "imul",
    "imulw": "imul",
    "notq": "not",
    "notl": "not",
    "negq": "neg",
    "negl": "neg",
    "rolq": "rol",
    "roll": "rol",
    "rorq": "ror",
    "rorl": "ror",
    "andnq": "andn",
    "andnl": "andn",
    "testq": "test",
    "testl": "test",
    "testw": "test",
    "testb": "test",
    "andq": "and",
    "andl": "and",
    "andw": "and",
    "andb": "and",
    "orq": "or",
    "orl": "or",
    "orw": "or",
    "orb": "or",
    "shrq": "shr",
    "shrl": "shr",
    "shrw": "shr",
    "sarq": "sar",
    "sarl": "sar",
    "sarw": "sar",
    "shlq": "shl",
    "shll": "shl",
    "shlw": "shl",
    "leaq": "lea",
    "decq": "dec",
    "decl": "dec",
    "incq": "inc",
    "incl": "inc",
    "popcntq": "popcnt",
    "popcntl": "popcnt",
    "tzcntq": "tzcnt",
    "tzcntl": "tzcnt",
    "lzcntq": "lzcnt",
    "lzcntl": "lzcnt",
    "cmovneq": "cmovne",
    "cmovnel": "cmovne",
    "cmoveq": "cmove",
    "cmovel": "cmove",
    "cmovlq": "cmovl",
    "cmovll": "cmovl",
    "cmovgeq": "cmovge",
    "cmovgel": "cmovge",
    "cmovbq": "cmovb",
    "cmovbl": "cmovb",
    "cmovaeq": "cmovae",
    "cmovael": "cmovae",
    "callq": "call",
    "jmpq": "jmp",
    "retq": "ret",
}

BRANCH_MNEMONICS = {
    "jz", "jnz", "je", "jne", "jmp", "jmpq", "call", "callq",
    "jb", "jae", "jbe", "ja",
    "jl", "jge", "jle", "jg",
    "jc", "jnc", "js", "jns",
}


def strip_c_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    out = []
    for line in text.splitlines():
        if "//" in line:
            line = line.split("//", 1)[0]
        out.append(line)
    return "\n".join(out)


def expand_gas_macros(text: str) -> str:
    macros: dict[str, tuple[list[str], list[str]]] = {}

    def _collect(m: re.Match[str]) -> str:
        name = m.group(1)
        raw_params = m.group(2).strip()
        params = [p.strip() for p in re.split(r"[\s,]+", raw_params) if p.strip()]
        body_lines = [ln for ln in m.group(3).splitlines() if ln.strip()]
        macros[name] = (params, body_lines)
        return ""

    stripped = re.sub(
        r"^\s*\.macro\s+(\w+)\s*([^\n]*)\n(.*?)^\s*\.endm\b",
        _collect,
        text,
        flags=re.M | re.S,
    )
    if not macros:
        return stripped

    # Expand nested macro invocations iteratively
    cur_lines = stripped.splitlines()
    for _ in range(4):
        changed = False
        out: list[str] = []
        for line in cur_lines:
            s = line.strip()
            if s and not s.startswith(("#", ".")) and not s.endswith(":"):
                parts = s.split(None, 1)
                if parts[0] in macros:
                    params, body_lines = macros[parts[0]]
                    args = split_operands(parts[1]) if len(parts) > 1 else []
                    assert len(args) == len(params), (
                        f"Macro {parts[0]} expected {len(params)} args, got {len(args)}: {s}"
                    )
                    for bline in body_lines:
                        expanded = bline
                        for p_name, a_val in zip(params, args):
                            expanded = re.sub(rf"\\{re.escape(p_name)}(?![A-Za-z0-9_])", a_val, expanded)
                        expanded = expanded.replace("\\()", "")
                        out.append(expanded)
                    changed = True
                    continue
            out.append(line)
        cur_lines = out
        if not changed:
            break
    return "\n".join(cur_lines)


def split_operands(s: str) -> list[str]:
    out = []
    cur = []
    depth = 0
    for ch in s:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        if ch == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    if cur:
        out.append("".join(cur).strip())
    return out


def eval_win64_lines(body: str) -> list[str]:
    """Extracts the lines active when _WIN64 is defined."""
    out = []
    state = "BOTH"  # BOTH, NOT_WIN64, WIN64
    for raw in body.splitlines():
        s = raw.strip()
        if not s:
            continue
        if s in ("#if !defined(_WIN64)", "#ifndef _WIN64"):
            state = "NOT_WIN64"
            continue
        if s in ("#if defined(_WIN64)", "#ifdef _WIN64"):
            state = "WIN64"
            continue
        if s == "#else":
            state = "WIN64" if state == "NOT_WIN64" else "NOT_WIN64"
            continue
        if s.startswith("#endif"):
            state = "BOTH"
            continue
        if state in ("BOTH", "WIN64"):
            out.append(s)
    return out


def infer_mem_ptr_prefix(mnem: str, ops: list[str]) -> str:
    if mnem == "leaq":
        return ""
    joined = " ".join(ops)
    if re.search(r"\{1to\d+\}", joined):
        if mnem.endswith("q"):
            return "QWORD PTR "
        return "DWORD PTR "
    if mnem in (
        "movzbl", "movzbq", "movsbl", "movsbq", "xorb", "movb", "addb", "subb",
        "cmpb", "testb", "andb", "orb", "vpextrb", "vpinsrb", "vpbroadcastb",
        "kmovb", "setne", "setbe", "sete", "setb", "setl",
    ):
        return "BYTE PTR "
    if mnem in (
        "movzwl", "movzwq", "movswl", "movswq", "movw", "xorw", "addw", "subw",
        "cmpw", "testw", "andw", "orw", "kmovw", "vpextrw", "vpinsrw", "vpbroadcastw",
    ):
        return "WORD PTR "
    if mnem in (
        "movq", "vmovq", "kmovq", "xorq", "addq", "subq", "cmpq", "sbbq", "adcq",
        "imulq", "notq", "negq", "rolq", "rorq", "testq", "andq", "orq", "shrq",
        "sarq", "shlq", "decq", "incq", "popcntq", "tzcntq", "lzcntq",
        "cmovneq", "cmoveq", "cmovlq", "cmovgeq", "cmovbq", "cmovaeq",
        "pextrq", "pinsrq", "vpextrq", "vpinsrq", "vpbroadcastq",
    ):
        return "QWORD PTR "
    if mnem in (
        "movl", "movslq", "xorl", "addl", "subl", "cmpl", "sbbl", "adcl",
        "imull", "notl", "negl", "roll", "rorl", "testl", "andl", "orl",
        "shrl", "sarl", "shll", "decl", "incl", "popcntl", "tzcntl", "lzcntl",
        "cmovnel", "cmovel", "cmovll", "cmovgel", "cmovbl", "cmovael",
        "movd", "vmovd", "vpbroadcastd", "vpextrd", "vpinsrd", "kmovd",
    ):
        return "DWORD PTR "
    if mnem in (
        "vpmovzxwd", "vpmovsxwd", "vpmovzxbw", "vpmovsxbw",
        "vpmovdw", "vpmovsdw", "vpmovusdw", "vpmovwb", "vpmovswb", "vpmovuswb",
    ):
        if "%zmm" in joined:
            return "YMMWORD PTR "
        if "%ymm" in joined:
            return "XMMWORD PTR "
        return "QWORD PTR "
    if mnem in (
        "vpmovzxbd", "vpmovsxbd", "vpmovzxwq", "vpmovsxwq",
        "vpmovdb", "vpmovsdb", "vpmovusdb", "vpmovqw", "vpmovsqw", "vpmovusqw",
    ):
        if "%zmm" in joined:
            return "XMMWORD PTR "
        if "%ymm" in joined:
            return "QWORD PTR "
        return "DWORD PTR "
    if mnem in ("vpmovzxbq", "vpmovsxbq"):
        if "%zmm" in joined:
            return "QWORD PTR "
        if "%ymm" in joined:
            return "DWORD PTR "
        return "WORD PTR "
    if mnem in (
        "vinserti128", "vextracti128", "vinserti32x4", "vextracti32x4",
        "vbroadcasti128", "vbroadcasti32x4",
    ):
        return "XMMWORD PTR "
    if mnem in (
        "vinserti64x4", "vextracti64x4", "vinserti32x8", "vextracti32x8",
        "vbroadcasti64x4", "vbroadcasti32x8",
    ):
        return "YMMWORD PTR "
    if "%zmm" in joined:
        return "ZMMWORD PTR "
    if "%ymm" in joined:
        return "YMMWORD PTR "
    return "XMMWORD PTR "


def format_masm_imm(val: int) -> str:
    if val < 0:
        return str(val)
    if val > 0x7FFFFFFF:
        hx = f"{val:X}"
        if hx[0] in "ABCDEF":
            hx = "0" + hx
        return f"{hx}h"
    return str(val)


def _extract_evex_decorators(op: str) -> tuple[str, str]:
    m = re.match(r"^(.*?)(\{(?:%k\d+|z|1to\d+)\}(?:\{(?:%k\d+|z|1to\d+)\})*)$", op.strip())
    if not m:
        return op.strip(), ""
    base = m.group(1).strip()
    deco = m.group(2).replace("%", "")
    return base, deco


def convert_att_op_to_masm(op: str, ptr_prefix: str, extern_data: set[str]) -> str:
    base_op, deco = _extract_evex_decorators(op)
    if base_op.startswith("$"):
        val = int(base_op[1:], 0)
        return format_masm_imm(val) + deco
    if base_op.startswith("%"):
        return re.sub(r"%(\w+)", r"\1", base_op) + deco
    m_lrip = re.match(r"^(?:(-?\d+)\+)?\.L(\w+)\(%rip\)$", base_op)
    if m_lrip:
        disp, sym = m_lrip.group(1), m_lrip.group(2)
        if disp and int(disp) != 0:
            dval = int(disp)
            op_str = f"[{sym} - {-dval}]" if dval < 0 else f"[{sym} + {dval}]"
            return f"{ptr_prefix}{op_str}{deco}"
        return f"{ptr_prefix}[{sym}]{deco}"
    m_sym = re.match(r"^(?:(-?\d+)\+)?SELENE_SYM\((\w+)\)\(%rip\)$", base_op)
    if m_sym:
        disp, sym = m_sym.group(1), m_sym.group(2)
        extern_data.add(sym)
        if disp and int(disp) != 0:
            dval = int(disp)
            op_str = f"[{sym} - {-dval}]" if dval < 0 else f"[{sym} + {dval}]"
            return f"{ptr_prefix}{op_str}{deco}"
        return f"{ptr_prefix}[{sym}]{deco}"
    m_mem = re.match(r"^(-?(?:0x[0-9a-fA-F]+|\d+))?\(%(\w+)(?:,\s*%(\w+)(?:,\s*(\d+))?)?\)$", base_op)
    if m_mem:
        disp, base, idx, scale = m_mem.group(1), m_mem.group(2), m_mem.group(3), m_mem.group(4)
        expr = base
        if idx:
            if scale and int(scale) != 1:
                expr += f" + {idx}*{scale}"
            else:
                expr += f" + {idx}"
        if disp and (int(disp, 0) != 0 or (base == "rsp" and not idx)):
            dval = int(disp, 0)
            if dval < 0:
                expr += f" - {-dval}"
            else:
                expr += f" + {dval}"
        return f"{ptr_prefix}[{expr}]{deco}"
    return base_op + deco


def format_masm_hex(val: int, width_hex: int) -> str:
    mask = (1 << (width_hex * 4)) - 1
    hx = f"{val & mask:0{width_hex}X}"
    if hx[0] in "ABCDEF":
        hx = "0" + hx
    return f"{hx}h"


def extract_rodata_blocks(text: str) -> list[tuple[str, list[tuple[str, list[int]]]]]:
    pre_text = text.split("\n.text", 1)[0] if "\n.text" in text else ""
    blocks: list[tuple[str, list[tuple[str, list[int]]]]] = []
    cur_sym = None
    cur_rows: list[tuple[str, list[int]]] = []
    for raw in pre_text.splitlines():
        s = raw.strip()
        m_lbl = re.match(r"^(?:\.L|SELENE_SYM\()(\w+)\)?\s*:$", s)
        if m_lbl:
            if cur_sym and cur_rows:
                blocks.append((cur_sym, cur_rows))
            cur_sym = m_lbl.group(1)
            cur_rows = []
            continue
        if cur_sym:
            for gdir, mdir in ((".quad ", "dq"), (".long ", "dd"), (".word ", "dw"), (".short ", "dw"), (".byte ", "db")):
                if s.startswith(gdir):
                    vals = [int(x.strip(), 0) for x in s[len(gdir):].split(",") if x.strip()]
                    cur_rows.append((mdir, vals))
                    break
    if cur_sym and cur_rows:
        blocks.append((cur_sym, cur_rows))
    return blocks


def translate_s_to_masm(s_filename: str, msvc_filename: str, check_only: bool = False) -> None:
    s_path = C_REPO / s_filename
    if not s_path.exists():
        return
    raw_text = s_path.read_text(encoding="utf-8")
    is_stub = "SELENE_PASSTHROUGH_STUB" in raw_text
    text = expand_gas_macros(strip_c_comments(raw_text))
    rodata_blocks = extract_rodata_blocks(text)
    rodata_names = {sym for sym, _ in rodata_blocks}
    funcs = re.findall(
        r"SELENE_FUNC_START\((\w+)\)\s*(.*?)SELENE_FUNC_END\(\1\)",
        text,
        re.S,
    )
    func_names = {fn for fn, _ in funcs}
    extern_procs: set[str] = set()
    extern_data: set[str] = set()

    proc_blocks: list[list[str]] = []
    for fname, body in funcs:
        win_lines = eval_win64_lines(body)
        p_lines = [
            f"PUBLIC {fname}",
            "ALIGN 16",
            f"{fname} PROC",
            "    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64",
        ]
        for line in win_lines:
            if line.endswith(":"):
                lbl = line[:-1].strip()
                if lbl.startswith(".L"):
                    lbl = lbl[2:]
                p_lines.append(f"{lbl}:")
                continue
            parts = line.split(None, 1)
            mnem = parts[0]
            if len(parts) == 1:
                masm_mnem = MASM_MNEMONIC_MAP.get(mnem, mnem)
                p_lines.append(f"    {masm_mnem}")
                continue
            ops_att = split_operands(parts[1])
            if mnem in BRANCH_MNEMONICS:
                target = ops_att[0].strip()
                m_ext = re.match(r"^SELENE_SYM\((\w+)\)$", target)
                if m_ext:
                    target = m_ext.group(1)
                    if target not in func_names:
                        extern_procs.add(target)
                elif target.startswith(".L"):
                    target = target[2:]
                masm_mnem = MASM_MNEMONIC_MAP.get(mnem, mnem)
                p_lines.append(f"    {masm_mnem} {target}")
                continue
            ptr_prefix = infer_mem_ptr_prefix(mnem, ops_att)
            if mnem == "movq":
                masm_mnem = "movq" if any("%xmm" in o for o in ops_att) else "mov"
            else:
                masm_mnem = MASM_MNEMONIC_MAP.get(mnem, mnem)

            ops_masm = [convert_att_op_to_masm(o, ptr_prefix, extern_data) for o in reversed(ops_att)]
            p_lines.append(f"    {masm_mnem} {', '.join(ops_masm)}")

        p_lines.extend([
            f"{fname} ENDP",
            "",
        ])
        proc_blocks.append(p_lines)

    extern_data -= rodata_names

    masm_lines = [
        "; Copyright (c) 2026 Andrey Kuvshinov",
        "; SPDX-License-Identifier: Apache-2.0 OR MIT",
    ]
    if is_stub:
        masm_lines.append("; SELENE_PASSTHROUGH_STUB")
    masm_lines.append("")

    for sym in sorted(extern_procs):
        masm_lines.append(f"EXTRN {sym}:PROC")
    for sym in sorted(extern_data):
        masm_lines.append(f"EXTRN {sym}:BYTE")
    if extern_procs or extern_data:
        masm_lines.append("")

    if rodata_blocks:
        width_map = {"dq": 16, "dd": 8, "dw": 4, "db": 2}
        masm_lines.append("_RDATA SEGMENT READONLY ALIGN(64) 'CONST'")
        for sym, rows in rodata_blocks:
            masm_lines.append("ALIGN 64")
            for r_idx, (mdir, vals) in enumerate(rows):
                w = width_map[mdir]
                val_str = ", ".join(format_masm_hex(v, w) for v in vals)
                if r_idx == 0:
                    masm_lines.append(f"{sym} {mdir} {val_str}")
                else:
                    masm_lines.append(f"    {mdir} {val_str}")
        masm_lines.extend(["_RDATA ENDS", ""])

    masm_lines.extend([
        ".code",
        "",
    ])
    for blk in proc_blocks:
        masm_lines.extend(blk)

    masm_lines.append("END")
    masm_lines.append("")
    content = "\n".join(masm_lines)
    out_path = C_REPO / "msvc" / msvc_filename
    if check_only:
        assert out_path.exists() and out_path.read_text(encoding="utf-8") == content, (
            f"msvc/{msvc_filename} is out of sync with {s_filename}"
        )
    else:
        out_path.write_text(content, encoding="utf-8")


def translate_arm64_s_to_armasm(s_filename: str, msvc_filename: str, check_only: bool = False) -> None:
    s_path = C_REPO / s_filename
    if not s_path.exists():
        return
    raw_text = s_path.read_text(encoding="utf-8")
    is_stub = "SELENE_PASSTHROUGH_STUB" in raw_text
    text = expand_gas_macros(strip_c_comments(raw_text))
    rodata_blocks = extract_rodata_blocks(text)
    rodata_names = {sym for sym, _ in rodata_blocks}
    funcs = re.findall(
        r"SELENE_FUNC_START\((\w+)\)\s*(.*?)SELENE_FUNC_END\(\1\)",
        text,
        re.S,
    )
    func_names = {fn for fn, _ in funcs}
    imports: set[str] = set()

    proc_blocks: list[list[str]] = []
    for fname, body in funcs:
        p_lines = [
            f"    EXPORT {fname}",
            f"{fname} PROC",
            "    hint #34 ; bti c",
        ]
        for raw in body.splitlines():
            s = raw.strip()
            if not s or s.startswith("#"):
                continue
            if s.endswith(":"):
                lbl = s[:-1].strip()
                if lbl.startswith(".L"):
                    lbl = lbl[2:]
                p_lines.append(f"{lbl}")
                continue
            m_adr = re.match(r"^SELENE_ARM64_ADR\((x\d+),\s*([.\w]+)\)$", s)
            if m_adr:
                reg, sym = m_adr.group(1), m_adr.group(2)
                if sym.startswith(".L"):
                    sym = sym[2:]
                elif sym not in rodata_names and sym not in func_names:
                    imports.add(sym)
                p_lines.append(f"    adrp {reg}, {sym}")
                p_lines.append(f"    add {reg}, {reg}, {sym}")
                continue
            m_call = re.match(r"^(b|bl)\s+SELENE_SYM\((\w+)\)$", s)
            if m_call:
                op_m, target = m_call.group(1), m_call.group(2)
                if target not in func_names:
                    imports.add(target)
                p_lines.append(f"    {op_m} {target}")
                continue
            s_conv = re.sub(r"\.L(\w+)", r"\1", s)
            s_conv = re.sub(
                r"^(s|u)xtl(2?)\s+(v\d+\.\w+),\s*(v\d+\.\w+)$",
                r"\1shll\2 \3, \4, #0",
                s_conv,
            )
            p_lines.append(f"    {s_conv}")
        p_lines.extend([
            "    ENDP",
            "",
        ])
        proc_blocks.append(p_lines)

    armasm_lines = [
        "; Copyright (c) 2026 Andrey Kuvshinov",
        "; SPDX-License-Identifier: Apache-2.0 OR MIT",
    ]
    if is_stub:
        armasm_lines.append("; SELENE_PASSTHROUGH_STUB")
    armasm_lines.append("")

    for sym in sorted(imports):
        armasm_lines.append(f"    IMPORT {sym}")
    if imports:
        armasm_lines.append("")

    if rodata_blocks:
        dir_map = {"dq": ("DCQ", 16), "dd": ("DCD", 8), "dw": ("DCW", 4), "db": ("DCB", 2)}
        armasm_lines.extend([
            "    AREA |.rdata|, DATA, READONLY, ALIGN=6",
            "",
        ])
        for sym, rows in rodata_blocks:
            armasm_lines.append("    ALIGN 64")
            armasm_lines.append(f"{sym}")
            for mdir, vals in rows:
                d_kw, w = dir_map[mdir]
                val_str = ", ".join(f"0x{v & ((1 << (w * 4)) - 1):0{w}X}" for v in vals)
                armasm_lines.append(f"    {d_kw} {val_str}")
            armasm_lines.append("")

    armasm_lines.extend([
        "    AREA |.text|, CODE, READONLY, ALIGN=4",
        "",
    ])
    for blk in proc_blocks:
        armasm_lines.extend(blk)

    armasm_lines.append("    END")
    armasm_lines.append("")
    content = "\n".join(armasm_lines)
    out_path = C_REPO / "msvc" / msvc_filename
    if check_only:
        assert out_path.exists() and out_path.read_text(encoding="utf-8") == content, (
            f"msvc/{msvc_filename} is out of sync with {s_filename}"
        )
    else:
        out_path.write_text(content, encoding="utf-8")


def main() -> int:
    check_only = "--check" in sys.argv[1:]
    (C_REPO / "msvc").mkdir(parents=True, exist_ok=True)
    translate_s_to_masm("selene_amd64.S", "selene_amd64.asm", check_only=check_only)
    translate_arm64_s_to_armasm("selene_arm64.S", "selene_arm64.asm", check_only=check_only)
    if check_only:
        print("OK: All MSVC (msvc/selene_*.asm) assembly files are in sync with .S sources.")
    else:
        print("OK: Generated all MSVC (msvc/selene_*.asm) assembly files from .S sources.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
