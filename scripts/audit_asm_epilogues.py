#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.
"""
Static and disassembly auditor for GNU GAS (selene_amd64.S, selene_arm64.S),
Microsoft MASM/ARMASM64 (msvc/selene_amd64.asm, msvc/selene_arm64.asm),
and compiled ELF/COFF object files (.o / .obj).

Verifies:
1. Complete function inventory across all 20 x86-64 and 10 ARM64 assembly kernels.
2. Zero hardware division (div/idiv/udiv/sdiv) and zero x87/scalar-FP instructions.
3. Epilogue register zeroization (100% of touched vector, opmask, and volatile GPRs wiped before RET).
4. Zero legacy-SSE instructions inside VEX/EVEX functions (no AVX-SSE transition penalties).
5. Zero 0x62 EVEX instruction bytes in any AVX2 kernel.
6. Windows x64 (_WIN64) ABI compliance (XMM6..XMM15, RSI, RDI save/restore + stack slot wipe,
   16-byte RSP alignment, R12..R15/RBX/RBP untouched, vzeroupper right before ret).
7. ARM64 AAPCS64 ABI compliance (zero stack frame, v8..v15 and x18..x30 untouched, zero FMOV ping-pong,
   baseline -march=armv8-a NEON compatibility).
8. Disassembly (objdump -d), CET/BTI ELF notes, and llvm-ml MASM x64 COFF assembly verification.
"""

from __future__ import annotations

import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

C_DIR = Path(__file__).resolve().parent.parent

EXPECTED_X86_KERNELS = [
    "selene_keccak_f1600_avx512",
    "selene_keccak_f1600_avx2",
    "selene_keccak_f1600_x4_avx512",
    "selene_keccak_f1600_x4_avx2",
    "selene_ntt288_avx512",
    "selene_ntt288_avx2",
    "selene_intt288_avx512",
    "selene_intt288_avx2",
    "selene_poly_mul_acc_avx512",
    "selene_poly_mul_acc_avx2",
    "selene_poly_add_avx512",
    "selene_poly_add_avx2",
    "selene_cbd2_avx512",
    "selene_cbd2_avx2",
    "selene_pack_poly12_avx512",
    "selene_pack_poly12_avx2",
    "selene_unpack_poly12_strict_avx512",
    "selene_unpack_poly12_strict_avx2",
    "selene_leech_cvp24_core_avx512",
    "selene_leech_cvp24_core_avx2",
]

X86_AVX512_EVEX_KERNELS = {
    "selene_keccak_f1600_avx512",
    "selene_keccak_f1600_x4_avx512",
    "selene_ntt288_avx512",
    "selene_intt288_avx512",
    "selene_poly_mul_acc_avx512",
    "selene_poly_add_avx512",
    "selene_cbd2_avx512",
    "selene_pack_poly12_avx512",
    "selene_unpack_poly12_strict_avx512",
    "selene_leech_cvp24_core_avx512",
}

X86_RETVAL_KERNELS = {
    "selene_unpack_poly12_strict_avx512",
    "selene_unpack_poly12_strict_avx2",
}

EXPECTED_ARM64_KERNELS = [
    "selene_keccak_f1600_arm64",
    "selene_keccak_f1600_x2_arm64",
    "selene_ntt288_arm64",
    "selene_intt288_arm64",
    "selene_poly_mul_acc_arm64",
    "selene_poly_add_arm64",
    "selene_cbd2_arm64",
    "selene_pack_poly12_arm64",
    "selene_unpack_poly12_strict_arm64",
    "selene_leech_cvp24_core_arm64",
]

ARM64_RETVAL_KERNELS = {
    "selene_unpack_poly12_strict_arm64",
}

LEGACY_SSE_MNEMONICS = {
    "movdqa", "movdqu", "movd", "movq_xmm", "pxor", "pand", "pandn", "por",
    "pshufb", "pshufd", "pclmulqdq", "paddb", "paddw", "paddd", "paddq",
    "psubb", "psubw", "psubd", "psubq", "pmullw", "pmulhw", "pmulhuw", "pmulhrsw",
    "pmulld", "pmuludq", "pmaddwd", "pmaddubsw",
    "pcmpeqb", "pcmpeqw", "pcmpeqd", "pcmpeqq", "pcmpgtb", "pcmpgtw", "pcmpgtd",
    "psllw", "pslld", "psllq", "pslldq", "psrlw", "psrld", "psrlq", "psrldq",
    "psraw", "psrad", "pmovsxbw", "pmovsxwd", "pmovzxbw", "pmovzxwd",
    "pabsw", "pabsd", "pminsd", "pminsw", "pmaxsd", "pmaxsw", "pmaxud",
    "pextrq", "pinsrq", "pextrw", "pinsrw", "punpcklqdq", "punpckhqdq",
    "packuswb", "packsswb", "packusdw", "packssdw",
}

FORBIDDEN_X86_DIV_FP_RE = re.compile(
    r"\b(?:div|divb|divw|divl|divq|idiv|idivb|idivw|idivl|idivq|"
    r"vdivps|vdivpd|vdivss|vdivsd|divps|divpd|divss|divsd|"
    r"fld|fst|fstp|fild|fistp|fmul|fadd|fsub|fdiv)\b"
)

FORBIDDEN_ARM64_DIV_FP_RE = re.compile(
    r"\b(?:udiv|sdiv|fdiv|fmul|fadd|fsub|fcvt|scvtf|ucvtf|fcvtzs|fcvtzu)\b"
)

X86_GPR_MAP = {
    "rax": "rax", "eax": "rax", "ax": "rax", "al": "rax", "ah": "rax",
    "rcx": "rcx", "ecx": "rcx", "cx": "rcx", "cl": "rcx", "ch": "rcx",
    "rdx": "rdx", "edx": "rdx", "dx": "rdx", "dl": "rdx", "dh": "rdx",
    "rsi": "rsi", "esi": "rsi", "si": "rsi", "sil": "rsi",
    "rdi": "rdi", "edi": "rdi", "di": "rdi", "dil": "rdi",
    "r8": "r8", "r8d": "r8", "r8w": "r8", "r8b": "r8",
    "r9": "r9", "r9d": "r9", "r9w": "r9", "r9b": "r9",
    "r10": "r10", "r10d": "r10", "r10w": "r10", "r10b": "r10",
    "r11": "r11", "r11d": "r11", "r11w": "r11", "r11b": "r11",
}
X86_GPR_RE = "|".join(sorted(X86_GPR_MAP.keys(), key=len, reverse=True))


def strip_c_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    out = []
    for line in text.splitlines():
        if "//" in line:
            line = line.split("//", 1)[0]
        out.append(line)
    return "\n".join(out)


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


def eval_abi_lines(body: str, win64: bool) -> list[str]:
    out = []
    state = "BOTH"
    for raw in body.splitlines():
        s = raw.strip()
        if not s:
            continue
        if s in ("#if !defined(_WIN64)", "#ifndef _WIN64"):
            state = "SYSV"
            continue
        if s in ("#if defined(_WIN64)", "#ifdef _WIN64"):
            state = "WIN64"
            continue
        if s == "#else":
            state = "WIN64" if state == "SYSV" else "SYSV"
            continue
        if s.startswith("#endif"):
            state = "BOTH"
            continue
        if state == "BOTH" or (win64 and state == "WIN64") or (not win64 and state == "SYSV"):
            out.append(s)
    return out


def split_body_and_epilogue(lines: list[str], epi_line_re: re.Pattern[str]) -> tuple[str, str]:
    idx = len(lines)
    while idx > 0:
        ln = lines[idx - 1].strip()
        if ln in ("ret", "retq", "vzeroupper") or ln.endswith(":") or epi_line_re.match(ln):
            idx -= 1
        else:
            break
    return "\n".join(lines[:idx]), "\n".join(lines[idx:])


def check_no_legacy_sse_in_vex(fn: str, lines: list[str]) -> None:
    uses_vex = any(
        re.match(r"^v[a-z0-9]+\b", ln.split()[0]) or "%ymm" in ln or "%zmm" in ln or "%k" in ln
        for ln in lines
        if ln and not ln.endswith(":")
    )
    if not uses_vex:
        return
    for ln in lines:
        if not ln or ln.endswith(":"):
            continue
        mnem = ln.split()[0]
        if mnem == "movq" and "%xmm" in ln:
            mnem = "movq_xmm"
        assert mnem not in LEGACY_SSE_MNEMONICS, (
            f"selene_amd64.S:{fn} mixes legacy SSE '{ln}' inside VEX/EVEX function"
        )


def check_no_evex_in_non_avx512_disasm(label: str, raw_disasm: str) -> None:
    expected_set = set(EXPECTED_X86_KERNELS)
    cur_parent_fn = ""
    for blk in re.split(r"(?=^[0-9a-f]+ <\w+>:\n)", raw_disasm, flags=re.M):
        m_hdr = re.match(r"^[0-9a-f]+ <(\w+)>:\n(.*)", blk, flags=re.S)
        if not m_hdr:
            continue
        fn, body = m_hdr.group(1), m_hdr.group(2)
        if fn in expected_set:
            cur_parent_fn = fn
        owner_fn = cur_parent_fn or fn
        for ln in body.splitlines():
            m_insn = re.match(r"^\s*[0-9a-f]+:\s+((?:[0-9a-f]{2}\s)+)\s*(.*)$", ln)
            if not m_insn:
                continue
            raw_bytes = m_insn.group(1).strip().split()
            insn_txt = m_insn.group(2).strip()
            if insn_txt:
                mnem = insn_txt.split()[0]
                assert not FORBIDDEN_X86_DIV_FP_RE.match(mnem), (
                    f"{label}:{owner_fn} emitted forbidden DIV/FP instruction: {ln.strip()}"
                )
            if owner_fn not in X86_AVX512_EVEX_KERNELS:
                assert raw_bytes[0].lower() != "62", (
                    f"{label}:{owner_fn} ({fn}) emitted forbidden 0x62 EVEX instruction: {ln.strip()}"
                )


def audit_c_amd64_S_and_masm() -> tuple[int, bool]:
    s_name = "selene_amd64.S"
    masm_name = "selene_amd64.asm"
    raw_s = (C_DIR / s_name).read_text(encoding="utf-8")
    is_stub = "SELENE_PASSTHROUGH_STUB" in raw_s
    s_text = expand_gas_macros(strip_c_comments(raw_s))
    masm_text = (C_DIR / "msvc" / masm_name).read_text(encoding="utf-8")

    s_blocks = re.findall(r"SELENE_FUNC_START\((\w+)\)(.*?)SELENE_FUNC_END\(\1\)", s_text, flags=re.S)
    masm_blocks = re.findall(r"(\w+)\s+PROC\b(.*?)\1\s+ENDP", masm_text, flags=re.S)
    assert [b[0] for b in s_blocks] == [b[0] for b in masm_blocks], (
        f"Function list mismatch between {s_name} and {masm_name}"
    )

    att_epi_re = re.compile(
        r"^(?:(?:pxor|vpxor|vpxord|vpxorq)\s+%[xyz]mm(\d+),\s*%[xyz]mm\1(?:,\s*%[xyz]mm\1)?|"
        r"kxor[wbqd]\s+%k(\d+),\s*%k\2,\s*%k\2|"
        r"xor[ql]\s+%(rax|eax|rcx|ecx|rdx|edx|rsi|esi|rdi|edi|r8|r8d|r9|r9d|r10|r10d|r11|r11d),\s*%\3|"
        r"v?movdqu\s+\d*\(%rsp\),\s*%xmm\d+|"
        r"movq\s+\d*\(%rsp\),\s*%(?:rsi|rdi)|"
        r"movq\s+\$0,\s*\d*\(%rsp\)|"
        r"vpxor\s+%xmm\d+,\s*%xmm\d+,\s*%xmm\d+|"
        r"vmovdqu\s+%[xy]mm\d+,\s*\d*\(%rsp\)|"
        r"addq\s+\$\d+,\s*%rsp)$"
    )
    masm_epi_re = re.compile(
        r"^(?:(?:pxor|vpxor|vpxord|vpxorq)\s+[xyz]mm(\d+),\s*[xyz]mm\1(?:,\s*[xyz]mm\1)?|"
        r"kxor[wbqd]\s+k(\d+),\s*k\2,\s*k\2|"
        r"xor\s+(rax|eax|rcx|ecx|rdx|edx|rsi|esi|rdi|edi|r8|r8d|r9|r9d|r10|r10d|r11|r11d),\s*\3|"
        r"v?movdqu\s+xmm\d+,\s*XMMWORD PTR \[rsp(?:\s*\+\s*\d+)?\]|"
        r"mov\s+(?:rsi|rdi),\s*QWORD PTR \[rsp(?:\s*\+\s*\d+)?\]|"
        r"mov\s+QWORD PTR \[rsp(?:\s*\+\s*\d+)?\],\s*0|"
        r"vmovdqu\s+(?:XMMWORD|YMMWORD) PTR \[rsp(?:\s*\+\s*\d+)?\],\s*[xy]mm\d+|"
        r"add\s+rsp,\s*\d+)$"
    )

    total_s = 0
    found_x86 = set()
    for (fn, s_body), (_, m_body) in zip(s_blocks, masm_blocks):
        total_s += 1
        found_x86.add(fn)

        assert not FORBIDDEN_X86_DIV_FP_RE.search(s_body), f"{s_name}:{fn} contains forbidden DIV/FP instruction"
        assert not FORBIDDEN_X86_DIV_FP_RE.search(m_body), f"{masm_name}:{fn} contains forbidden DIV/FP instruction"

        for forbidden in ("rbx", "rbp", "r12", "r13", "r14", "r15"):
            assert not re.search(rf"\b{forbidden}\b", s_body), f"{s_name}:{fn} touches callee-saved %{forbidden}"
            assert not re.search(rf"\b{forbidden}\b", m_body), f"{masm_name}:{fn} touches callee-saved {forbidden}"

        if fn not in X86_AVX512_EVEX_KERNELS:
            assert not re.search(r"\b(?:vpxord|vpxorq|vpandd|vpandq|vpord|vporq|vpternlog)\b|%zmm|%k[0-7]", s_body), (
                f"{s_name}:{fn} uses EVEX-only mnemonic or register in non-AVX-512 kernel"
            )

        if is_stub:
            continue

        touched_xmm_win = sorted(set(int(x) for x in re.findall(r"\b[xyz]mm(\d+)\b", m_body) if 6 <= int(x) <= 15))
        touched_gpr_win = [g for g in ("rsi", "rdi") if re.search(rf"\b{g}\b", m_body)]
        if touched_xmm_win or touched_gpr_win:
            m_sub = re.search(r"sub rsp, (\d+)", m_body)
            m_add = re.search(r"add rsp, (\d+)", m_body)
            assert m_sub and m_add and m_sub.group(1) == m_add.group(1), f"{masm_name}:{fn} mismatched rsp sub/add"
            frame_sz = int(m_sub.group(1))
            assert frame_sz % 16 == 8, f"{masm_name}:{fn} Win64 frame size {frame_sz} does not align RSP to 16 bytes"
            for x in touched_xmm_win:
                m_save = re.search(rf"v?movdqu XMMWORD PTR \[rsp(?:\s*\+\s*(\d+))?\], xmm{x}\b", m_body)
                assert m_save, f"{masm_name}:{fn} missing Win64 save for xmm{x}"
                off = int(m_save.group(1) or 0)
                if off == 0:
                    assert re.search(rf"v?movdqu xmm{x}, XMMWORD PTR \[rsp(?:\s*\+\s*0)?\]", m_body), (
                        f"{masm_name}:{fn} missing restore for xmm{x}"
                    )
                else:
                    assert re.search(rf"v?movdqu xmm{x}, XMMWORD PTR \[rsp \+ {off}\]", m_body), (
                        f"{masm_name}:{fn} missing restore for xmm{x}"
                    )
            for g in touched_gpr_win:
                m_save = re.search(rf"mov QWORD PTR \[rsp(?:\s*\+\s*(\d+))?\], {g}\b", m_body)
                assert m_save, f"{masm_name}:{fn} missing Win64 save for {g}"
                off = int(m_save.group(1) or 0)
                if off == 0:
                    assert re.search(rf"mov {g}, QWORD PTR \[rsp(?:\s*\+\s*0)?\]", m_body), (
                        f"{masm_name}:{fn} missing Win64 restore for {g}"
                    )
                else:
                    assert f"mov {g}, QWORD PTR [rsp + {off}]" in m_body, f"{masm_name}:{fn} missing Win64 restore for {g}"

        for abi_label, is_win64 in (("SysV", False), ("_WIN64", True)):
            abi_lines = eval_abi_lines(s_body, is_win64)
            check_no_legacy_sse_in_vex(fn, abi_lines)
            core_txt, epi_txt = split_body_and_epilogue(abi_lines, att_epi_re)

            all_vec = set(int(x) for x in re.findall(r"%[xyz]mm(\d+)\b", core_txt))
            if is_win64:
                all_vec -= set(range(6, 16))
            zeroed_vec = set(
                int(m.group(1))
                for m in re.finditer(r"\b(?:pxor|vpxor|vpxord|vpxorq)\s+%[xyz]mm(\d+),\s*%[xyz]mm\1(?:,\s*%[xyz]mm\1)?\b", epi_txt)
            )
            if is_win64:
                zeroed_vec -= set(range(6, 16))
            unzero_v = sorted(all_vec - zeroed_vec)
            extra_v = sorted(zeroed_vec - all_vec)
            assert not unzero_v and not extra_v, (
                f"{s_name}:{fn} [{abi_label}] vector parity mismatch: unzero_v={unzero_v}, extra_v={extra_v}"
            )

            if "vzeroupper" in epi_txt:
                vzu_pos = epi_txt.index("vzeroupper")
                after_vzu = epi_txt[vzu_pos:]
                assert not re.search(r"\b(?:pxor|vpxor|vpxord|vpxorq|kxor)\b", after_vzu), (
                    f"{s_name}:{fn} [{abi_label}] vector/opmask zeroing appears after vzeroupper"
                )

            all_k = set(int(k) for k in re.findall(r"%k([1-7])\b", core_txt))
            zeroed_k = set(
                int(m.group(1))
                for m in re.finditer(r"\bkxor[wbqd]\s+%k([1-7]),\s*%k\1,\s*%k\1\b", epi_txt)
            )
            assert all_k == zeroed_k, (
                f"{s_name}:{fn} [{abi_label}] opmask parity mismatch: unzero_k={sorted(all_k - zeroed_k)}, extra_k={sorted(zeroed_k - all_k)}"
            )

            all_gpr = set(X86_GPR_MAP[r] for r in re.findall(rf"%({X86_GPR_RE})\b", core_txt))
            if is_win64:
                all_gpr -= {"rsi", "rdi"}
            if fn in X86_RETVAL_KERNELS:
                all_gpr -= {"rax"}
            zeroed_gpr = set(
                X86_GPR_MAP[m.group(1)]
                for m in re.finditer(
                    r"\bxor[ql]\s+%(rax|eax|rcx|ecx|rdx|edx|rsi|esi|rdi|edi|r8|r8d|r9|r9d|r10|r10d|r11|r11d),\s*%\1\b",
                    epi_txt,
                )
            )
            if is_win64:
                zeroed_gpr -= {"rsi", "rdi"}
            unzero_g = sorted(all_gpr - zeroed_gpr)
            extra_g = sorted(zeroed_gpr - all_gpr)
            assert not unzero_g and not extra_g, (
                f"{s_name}:{fn} [{abi_label}] GPR parity mismatch: unzero_g={unzero_g}, extra_g={extra_g}"
            )

        m_lines = [l.strip() for l in m_body.splitlines() if l.strip()]
        m_core_txt, m_epi_txt = split_body_and_epilogue(m_lines[1:], masm_epi_re)
        m_all_vec = set(int(x) for x in re.findall(r"\b[xyz]mm(\d+)\b", m_core_txt)) - set(range(6, 16))
        m_zeroed_vec = set(
            int(m.group(1))
            for m in re.finditer(r"\b(?:pxor|vpxor|vpxord|vpxorq)\s+[xyz]mm(\d+),\s*[xyz]mm\1(?:,\s*[xyz]mm\1)?\b", m_epi_txt)
        ) - set(range(6, 16))
        assert m_all_vec == m_zeroed_vec, (
            f"{masm_name}:{fn} vector parity mismatch: unzero_v={sorted(m_all_vec - m_zeroed_vec)}, extra_v={sorted(m_zeroed_vec - m_all_vec)}"
        )

        m_all_k = set(int(k) for k in re.findall(r"(?:\b|\{)k([1-7])\b", m_core_txt))
        m_zeroed_k = set(
            int(m.group(1))
            for m in re.finditer(r"\bkxor[wbqd]\s+k([1-7]),\s*k\1,\s*k\1\b", m_epi_txt)
        )
        assert m_all_k == m_zeroed_k, (
            f"{masm_name}:{fn} opmask parity mismatch: unzero_k={sorted(m_all_k - m_zeroed_k)}, extra_k={sorted(m_zeroed_k - m_all_k)}"
        )

        m_all_gpr = set(X86_GPR_MAP[r] for r in re.findall(rf"\b({X86_GPR_RE})\b", m_core_txt)) - {"rsi", "rdi"}
        if fn in X86_RETVAL_KERNELS:
            m_all_gpr -= {"rax"}
        m_zeroed_gpr = set(
            X86_GPR_MAP[m.group(1)]
            for m in re.finditer(
                r"\bxor\s+(rax|eax|rcx|ecx|rdx|edx|rsi|esi|rdi|edi|r8|r8d|r9|r9d|r10|r10d|r11|r11d),\s*\1\b",
                m_epi_txt,
            )
        ) - {"rsi", "rdi"}
        assert m_all_gpr == m_zeroed_gpr, (
            f"{masm_name}:{fn} GPR parity mismatch: unzero_g={sorted(m_all_gpr - m_zeroed_gpr)}, extra_g={sorted(m_zeroed_gpr - m_all_gpr)}"
        )

        uses_wide_vec = bool(re.search(r"\b[yz]mm\d+\b|\bxmm(?:1[6-9]|2\d|3[01])\b", m_body))
        assert m_lines[0] == "db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64", (
            f"{masm_name}:{fn} does not start with endbr64 (got {m_lines[0]})"
        )
        assert m_lines[-1] == "ret", f"{masm_name}:{fn} does not end with ret"
        if uses_wide_vec:
            assert m_lines[-2] == "vzeroupper", (
                f"{masm_name}:{fn} does not have vzeroupper immediately before ret (got {m_lines[-2]})"
            )

    assert found_x86 == set(EXPECTED_X86_KERNELS), (
        f"x86-64 kernel inventory mismatch: missing={set(EXPECTED_X86_KERNELS) - found_x86}, extra={found_x86 - set(EXPECTED_X86_KERNELS)}"
    )
    mode_tag = " [PASSTHROUGH STUB]" if is_stub else ""
    print(
        f"OK [C amd64 .S & msvc/{masm_name}]{mode_tag}: Audited {total_s} .S functions (SysV + _WIN64) and {total_s} MASM PROC functions. "
        f"0 DIV/FP, 0 EVEX in AVX2, ABI & epilogue clean (unzero_v=0, extra_v=0, unzero_k=0, unzero_g=0, extra_g=0)."
    )
    return total_s, is_stub


def audit_c_arm64_S_and_armasm() -> tuple[int, bool]:
    raw_s = (C_DIR / "selene_arm64.S").read_text(encoding="utf-8")
    is_stub = "SELENE_PASSTHROUGH_STUB" in raw_s
    s_text = expand_gas_macros(strip_c_comments(raw_s))
    m_text = (C_DIR / "msvc" / "selene_arm64.asm").read_text(encoding="utf-8")

    s_blocks = re.findall(r"SELENE_FUNC_START\((\w+)\)(.*?)SELENE_FUNC_END\(\1\)", s_text, flags=re.S)
    m_blocks = re.findall(r"(\w+)\s+PROC\b(.*?)ENDP", m_text, flags=re.S)
    assert [b[0] for b in s_blocks] == [b[0] for b in m_blocks], (
        "Function list mismatch between selene_arm64.S and msvc/selene_arm64.asm"
    )

    arm_zero_re = re.compile(
        r"^(?:eor\s+v(\d+)\.16b,\s*v\1\.16b,\s*v\1\.16b|movi\s+v(\d+)\.(?:16b|2d),\s*#0|mov\s+[xw](\d+),\s*(?:xzr|wzr|#0))$"
    )

    total = 0
    found_arm64 = set()
    for (fn, s_body), (_, m_body) in zip(s_blocks, m_blocks):
        total += 1
        found_arm64.add(fn)
        assert not FORBIDDEN_ARM64_DIV_FP_RE.search(s_body), f"selene_arm64.S:{fn} contains forbidden DIV/FP instruction"
        assert not FORBIDDEN_ARM64_DIV_FP_RE.search(m_body), f"msvc/selene_arm64.asm:{fn} contains forbidden DIV/FP instruction"

        for r in range(18, 31):
            assert not re.search(rf"\b[xw]{r}\b", s_body), f"selene_arm64.S:{fn} touches x{r}/w{r}"
            assert not re.search(rf"\b[xw]{r}\b", m_body), f"msvc/selene_arm64.asm:{fn} touches x{r}/w{r}"

        touched_v_callee = sorted(set(int(v) for v in re.findall(r"\b[vdq](\d+)\b", s_body) if 8 <= int(v) <= 15))
        assert not touched_v_callee, f"selene_arm64.S:{fn} touches callee-saved v8..v15: {touched_v_callee}"
        assert not re.search(r"\bfmov\b", s_body), f"selene_arm64.S:{fn} uses forbidden GPR<->NEON fmov ping-pong"

        if is_stub:
            continue

        assert not re.search(r"\b(?:sub|add)\s+sp,\s*sp\b", s_body), f"selene_arm64.S:{fn} allocates stack frame"

        if fn == "selene_keccak_f1600_arm64":
            assert not re.search(r"\bv\d+\b", s_body), f"selene_arm64.S:{fn} must stay 100% in base A64 GPRs"

        for src_label, body_txt in (("selene_arm64.S", s_body), ("msvc/selene_arm64.asm", m_body)):
            lines = [l.strip() for l in body_txt.splitlines() if l.strip() and not l.strip().startswith("hint")]
            core_txt, epi_txt = split_body_and_epilogue(lines, arm_zero_re)
            all_v = set(int(v) for v in re.findall(r"\bv(\d+)\b", core_txt))
            zeroed_v = set(
                int(m.group(1) or m.group(2))
                for m in re.finditer(
                    r"\b(?:eor\s+v(\d+)\.16b,\s*v\1\.16b,\s*v\1\.16b|movi\s+v(\d+)\.(?:16b|2d),\s*#0)\b",
                    epi_txt,
                )
            )
            assert all_v == zeroed_v, (
                f"{src_label}:{fn} V-reg parity mismatch: unzero_v={sorted(all_v - zeroed_v)}, extra_v={sorted(zeroed_v - all_v)}"
            )

            all_x = set(int(r) for r in re.findall(r"\b[xw](\d+)\b", core_txt))
            if fn in ARM64_RETVAL_KERNELS:
                all_x -= {0}
            zeroed_x = set(
                int(m.group(1))
                for m in re.finditer(r"\bmov\s+[xw](\d+),\s*(?:xzr|wzr|#0)\b", epi_txt)
            )
            assert all_x == zeroed_x, (
                f"{src_label}:{fn} X-reg parity mismatch: unzero_g={sorted(all_x - zeroed_x)}, extra_g={sorted(zeroed_x - all_x)}"
            )

    assert found_arm64 == set(EXPECTED_ARM64_KERNELS), (
        f"ARM64 kernel inventory mismatch: missing={set(EXPECTED_ARM64_KERNELS) - found_arm64}, extra={found_arm64 - set(EXPECTED_ARM64_KERNELS)}"
    )
    mode_tag = " [PASSTHROUGH STUB]" if is_stub else ""
    print(
        f"OK [C arm64 .S & msvc/selene_arm64.asm]{mode_tag}: Audited {total} functions. "
        f"0 DIV/FP, AAPCS64 ABI, anti-ping-pong & epilogue clean (unzero_v=0, extra_v=0, unzero_g=0, extra_g=0)."
    )
    return total, is_stub


def _find_host_cc() -> str | None:
    env_cc = os.environ.get("CC", "").strip()
    if env_cc:
        tok = env_cc.split()[0]
        found = shutil.which(tok)
        if found:
            return found
    for cand in (
        "gcc", "cc", "clang",
        "gcc-14", "gcc-13", "gcc-12", "gcc-11", "gcc-10", "gcc-9", "gcc-8",
        "clang-18", "clang-16", "clang-14", "clang-12", "clang-10", "clang-8",
    ):
        found = shutil.which(cand)
        if found:
            return found
    return None


def audit_objdump(x86_is_stub: bool, arm_is_stub: bool) -> None:
    if not sys.platform.startswith("linux") or not shutil.which("objdump") or not shutil.which("readelf"):
        print("SKIP [objdump -d]: Non-Linux host or missing ELF objdump/readelf.")
        return
    x86_srcs = ["selene_amd64.S"]
    x86_sysv_count = 0
    x86_win64_count = 0
    arm_fn_count = 0
    msvc_coff_ok = False
    mach = platform.machine().lower()
    host_cc = _find_host_cc()
    x86_cc = host_cc if mach in ("x86_64", "amd64") else shutil.which("x86_64-linux-gnu-gcc")
    x86_objdump = "objdump" if mach in ("x86_64", "amd64") else shutil.which("x86_64-linux-gnu-objdump")
    arm_cc = host_cc if mach in ("aarch64", "arm64") else shutil.which("aarch64-linux-gnu-gcc")
    arm_objdump = "objdump" if mach in ("aarch64", "arm64") else shutil.which("aarch64-linux-gnu-objdump")
    llvm_ml = shutil.which("llvm-ml")

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp = Path(tmpdir)
        if x86_cc and x86_objdump:
            for src in x86_srcs:
                obj_sysv = tmp / f"{src}.sysv.o"
                obj_win64 = tmp / f"{src}.win64.o"
                subprocess.run([x86_cc, "-I", str(C_DIR), "-c", str(C_DIR / src), "-o", str(obj_sysv)], check=True)
                subprocess.run([x86_cc, "-I", str(C_DIR), "-D_WIN64", "-c", str(C_DIR / src), "-o", str(obj_win64)], check=True)

                raw_sysv = subprocess.check_output([x86_objdump, "-d", str(obj_sysv)], text=True)
                check_no_evex_in_non_avx512_disasm(f"{src} (SysV)", raw_sysv)
                raw_win64 = subprocess.check_output([x86_objdump, "-d", str(obj_win64)], text=True)
                check_no_evex_in_non_avx512_disasm(f"{src} (_WIN64)", raw_win64)

                out_sysv = subprocess.check_output([x86_objdump, "-d", "--no-show-raw-insn", str(obj_sysv)], text=True)
                for blk in re.split(r"(?=^[0-9a-f]+ <\w+>:\n)", out_sysv, flags=re.M):
                    m_hdr = re.match(r"^[0-9a-f]+ <(\w+)>:\n(.*)", blk, flags=re.S)
                    if not m_hdr:
                        continue
                    fn, body = m_hdr.group(1), m_hdr.group(2)
                    x86_sysv_count += 1
                    if not x86_is_stub:
                        rsp_refs = re.findall(r"[^\s,]*\(%rsp\)", body)
                        assert not rsp_refs, f"{src}:{fn} has unexpected stack references in SysV object: {rsp_refs}"
                        assert not re.search(r"\b(?:sub|add)\b[^\n]*%rsp", body), (
                            f"{src}:{fn} adjusts %rsp in SysV object"
                        )
                    insns = [
                        l.strip()
                        for l in body.strip().splitlines()
                        if l.strip() and not l.strip().endswith(":") and not re.search(r"\b(nop|nopl|nopw|cs nopw)\b|xchg\s+%ax,%ax", l)
                    ]
                    assert insns[0].endswith("endbr64"), f"{src}:{fn} does not start with endbr64: {insns[0]}"
                    if not x86_is_stub:
                        assert insns[-1].endswith("ret") or insns[-1].endswith("retq"), (
                            f"{src}:{fn} does not end with ret: {insns[-1]}"
                        )

                notes_sysv = subprocess.check_output(["readelf", "-n", str(obj_sysv)], text=True)
                assert "IBT" in notes_sysv and "SHSTK" in notes_sysv, f"{src} missing CET IBT/SHSTK note: {notes_sysv}"

                out_win64 = subprocess.check_output([x86_objdump, "-d", "--no-show-raw-insn", str(obj_win64)], text=True)
                for blk in re.split(r"(?=^[0-9a-f]+ <\w+>:\n)", out_win64, flags=re.M):
                    m_hdr = re.match(r"^[0-9a-f]+ <(\w+)>:\n(.*)", blk, flags=re.S)
                    if not m_hdr:
                        continue
                    fn, body = m_hdr.group(1), m_hdr.group(2)
                    x86_win64_count += 1
                    insns = [
                        l.strip()
                        for l in body.strip().splitlines()
                        if l.strip() and not l.strip().endswith(":") and not re.search(r"\b(nop|nopl|nopw|cs nopw)\b|xchg\s+%ax,%ax", l)
                    ]
                    assert insns[0].endswith("endbr64"), f"{src} (_WIN64):{fn} does not start with endbr64: {insns[0]}"
                    if not x86_is_stub:
                        assert insns[-1].endswith("ret") or insns[-1].endswith("retq"), (
                            f"{src} (_WIN64):{fn} does not end with ret: {insns[-1]}"
                        )

        if llvm_ml:
            msvc_obj = tmp / "selene_amd64.obj"
            subprocess.run(
                [llvm_ml, "-m64", "/c", "/Fo", str(msvc_obj), str(C_DIR / "msvc" / "selene_amd64.asm")],
                check=True,
                stdout=subprocess.DEVNULL,
            )
            raw_coff = subprocess.check_output(["objdump", "-d", str(msvc_obj)], text=True)
            check_no_evex_in_non_avx512_disasm("msvc/selene_amd64.obj", raw_coff)
            relocs = subprocess.check_output(["objdump", "-r", str(msvc_obj)], text=True)
            assert "IMAGE_REL_AMD64_ADDR32" not in relocs, (
                f"selene_amd64.obj contains non-RIP-relative ADDR32 relocation:\n{relocs}"
            )
            msvc_coff_ok = msvc_obj.exists() and msvc_obj.stat().st_size > 0

        if arm_cc and arm_objdump:
            obj_arm = tmp / "selene_arm64.o"
            subprocess.run(
                [arm_cc, "-I", str(C_DIR), "-march=armv8-a", "-c", str(C_DIR / "selene_arm64.S"), "-o", str(obj_arm)],
                check=True,
            )
            notes_arm = subprocess.check_output(["readelf", "-n", str(obj_arm)], text=True)
            assert "BTI" in notes_arm and "PAC" in notes_arm, f"selene_arm64.o missing BTI/PAC note: {notes_arm}"
            out_arm = subprocess.check_output([arm_objdump, "-d", "--no-show-raw-insn", str(obj_arm)], text=True)
            for blk in re.split(r"(?=^[0-9a-f]+ <\w+>:\n)", out_arm, flags=re.M):
                m_hdr = re.match(r"^[0-9a-f]+ <(\w+)>:\n(.*)", blk, flags=re.S)
                if not m_hdr:
                    continue
                fn, body = m_hdr.group(1), m_hdr.group(2)
                arm_fn_count += 1
                assert not FORBIDDEN_ARM64_DIV_FP_RE.search(body), (
                    f"selene_arm64.o:{fn} emitted forbidden DIV/FP instruction"
                )
                if not arm_is_stub:
                    sp_refs = [l.strip() for l in body.splitlines() if re.search(r"\bsp\b", l)]
                    assert not sp_refs, f"selene_arm64.o:{fn} unexpected sp instruction: {sp_refs}"
                insns = [l.strip() for l in body.strip().splitlines() if l.strip() and not l.strip().endswith(":") and not re.search(r"\bnop\b", l)]
                assert "bti\tc" in insns[0] or "hint\t#0x22" in insns[0], (
                    f"selene_arm64.o:{fn} does not start with bti c: {insns[0]}"
                )
                if not arm_is_stub:
                    assert insns[-1].endswith("ret"), f"selene_arm64.o:{fn} does not end with ret: {insns[-1]}"

    coff_msg = ", plus llvm-ml Win64 COFF assembly OK" if msvc_coff_ok else ""
    print(
        f"OK [objdump -d]: Verified {x86_sysv_count} SysV x86_64, {x86_win64_count} _WIN64 x86_64, "
        f"and {arm_fn_count} aarch64 compiled object functions{coff_msg}. Zero DIV/FP, zero 0x62 EVEX in non-AVX512."
    )


def main() -> int:
    _, x86_is_stub = audit_c_amd64_S_and_masm()
    _, arm_is_stub = audit_c_arm64_S_and_armasm()
    audit_objdump(x86_is_stub, arm_is_stub)
    return 0


if __name__ == "__main__":
    sys.exit(main())
