## SELENE Auxiliary Scripts

Standalone verification, benchmarking, and assembly code-generation scripts for `selene-c`.

## Tools

### 1. `verify_cross_kat.py`

Cross-language tier-by-tier and full Cartesian product (`Go[tier_A] x C[tier_B]`) KAT parity harness comparing Go (`selene`) and C (`selene-c`) across Leech lattice Voronoi boundary tie vectors, SELENE-1, SELENE-3, and SELENE-5 deterministic key generation, encapsulation, decapsulation, implicit-rejection tamper vectors (`rej_u0`, `rej_utrail`, `rej_vtail`), standalone `pqclean` and `supercop` packages, and runtime tier introspection across all execution tiers (`purego` <-> `purec`, `avx2`, `avx512` on x86-64, `purec` and `arm64` under `qemu-aarch64-static -cpu max`, and Big-Endian `s390x` under `qemu-s390x-static`), asserting 100% bit-for-bit equality. Resolves the Go repository via `SELENE_GO_DIR` or adjacent local paths when present.

```bash
python3 scripts/verify_cross_kat.py
SELENE_GO_DIR=/path/to/selene python3 scripts/verify_cross_kat.py --full
```

### 2. `run_bench.py`

Automated multi-tier benchmark runner executing `./selene_test --bench` across all supported hardware dispatch tiers on the current host (`purec`, `avx2`, `avx512` on x86-64; `purec`, `arm64` on aarch64) and printing a consolidated Markdown table with single-core latency (ns/op) and cycle counts (cycles/op).

```bash
python3 scripts/run_bench.py
```

### 3. `gen_msvc_asm.py`

Self-contained generator for Microsoft MASM (`ml64.exe` / `llvm-ml`, `msvc/selene_amd64.asm`) and ARMASM64 (`armasm64.exe`, `msvc/selene_arm64.asm`) assembly files directly from GNU GAS (`selene_amd64.S` and `selene_arm64.S`) sources. Supports `--check` to verify zero drift between `.S` and `msvc/*.asm`.

```bash
python3 scripts/gen_msvc_asm.py
python3 scripts/gen_msvc_asm.py --check
```

### 4. `audit_asm_epilogues.py`

Static and disassembly (`objdump -d`) auditor for GNU GAS (`selene_amd64.S`, `selene_arm64.S`), Microsoft MASM / ARMASM64 (`msvc/selene_amd64.asm`, `msvc/selene_arm64.asm`), and compiled object files (`.o` / `.obj`). Verifies:
- Complete function inventory across all 20 x86-64 and 10 ARM64 assembly kernels
- Zero hardware division (`div`, `idiv`, `udiv`, `sdiv`) and zero floating-point instructions
- Zero-byte stack frames on SysV x86-64 and AAPCS64 ARM64 functions
- 100% epilogue vector (`xmm`/`ymm`/`zmm`/`v0..v31`), opmask (`k1..k7`), and volatile GPR zeroization strictly before `vzeroupper` and `ret`
- Zero `0x62` EVEX prefixes in `avx2` object symbols across SysV, `_WIN64`, and MASM COFF
- Zero legacy-SSE instructions inside VEX/EVEX functions
- Windows x64 (`_WIN64`) non-volatile register (`XMM6..XMM15`, `RSI`, `RDI`) save/restore and stack-slot wiping
- ARM64 AAPCS64 (`v8..v15`, `x18..x30`) callee-saved register preservation, baseline `-march=armv8-a` compatibility, anti-ping-pong GPR purity, and `bti c` / `endbr64` landing pads

```bash
python3 scripts/audit_asm_epilogues.py
```
