## SELENE: One-Pass Post-Quantum Leech Lattice (Lambda_24) Module-LWE KEM (SELENE-1, SELENE-3, SELENE-5) C99 + Assembly Library

ISO C99 and multi-architecture SIMD assembly implementation (`libselene`) of the **SELENE** one-pass IND-CCA2 post-quantum key encapsulation mechanism across NIST Security Categories 1, 3, and 5 (**SELENE-1**, **SELENE-3**, **SELENE-5**) over the 3-smooth cyclotomic trinomial ring Z_3457[X] / (X^288 - X^144 + 1) and FIPS 202 SHAKE256, maintaining bit-exact Known-Answer Test parity with the companion Go + Plan 9 Assembly library **[everanium/selene](https://github.com/everanium/selene)**:

1. **Half-Hadamard Leech Lattice (M_24 / Lambda_24) Zero-Padding Torus Reconciliation (+6.02 dB Coding Gain)**: Rotating the integer Leech lattice L_24 = sqrt(8) * Lambda_24 by twelve 2x2 Hadamard pair blocks forms M_24 = (1/2) * diag(H_2, ..., H_2) * L_24 subset Z^24 with 4Z^24 subset M_24 and exact quotient index [M_24 : 4Z^24] = 2^24. Arithmetic torus embedding ((v * 3457 + 2) >> 2) into {0, 864, 1729, 2593}^24 encodes 24 bits per 24 ring coordinates (1.000 bit/coordinate, zero padding bits across 11 blocks = 264 bits = 33 bytes) at minimum squared Euclidean torus distance q^2 — 4.0x (+6.0206 dB) larger than 1D scalar reconciliation (q^2 / 4) and 2.0x (+3.0103 dB) larger than E_8 reconciliation (q^2 / 2).
2. **+12.5% Module-LWE Dimensions, Uniform CBD_2 Noise, and Certified Joint-Convolution DFR**: SELENE invests the +6.02 dB Leech lattice margin into elevated Module-LWE dimensions kn in {576, 864, 1152} (k in {2, 3, 4} over n = 288 = 12 * 24) with uniform centered binomial noise eta_1 = eta_2 = 2 across all categories, raising Primal Core-SVP blocksize to beta = 439 / 713 / 996 (+9.6 / +26.0 / +35.6 classical bits and +8.7 / +23.6 / +32.3 quantum bits over FIPS 203 ML-KEM-512/768/1024) while certifying Hubbard-Stratonovich Joint-Convolution DFR upper bounds **<= 2^-148.34** (SELENE-1), **<= 2^-200.22** (SELENE-3), and **<= 2^-267.97** (SELENE-5, via lossless 12-bit Encode12(u) with zero u-compression noise).
3. **Zero-Division Pure-Integer C99 + SIMD Assembly, Zero Heap Allocations, and Full Stack/Register Zeroization**: Executes 100% pure-integer constant-time arithmetic with zero external library dependencies, zero dynamic heap allocations (`malloc` / `calloc` / `realloc` / `free`), zero C SIMD intrinsics, zero `__uint128_t` dependencies, zero floating-point operations, zero hardware integer division instructions (`DIV` / `IDIV` / `UDIV` / `SDIV`), zero secret-indexed lookup tables, associative (dist2, cand_id) Voronoi tie-breaking, a single symmetric primitive (domain-separated FIPS 202 SHAKE256 across all seven random oracles), strict < 3457 public-key canonicality across all 288 * k slots, runtime CPU dispatch across `avx512`, `avx2`, `arm64`, and portable Big/Little-Endian 32/64-bit `purec`, standalone `pqclean/` and `supercop/` C99 packages, and verified stack/register zeroization (`selene_zeroize_test`).

[![C Standard: C99 / C11](https://img.shields.io/badge/C-C99_%2F_C11-blue.svg)](selene.h)
[![static-analysis: passing](https://img.shields.io/badge/static--analysis-passing-green)](Makefile)
[![Coverage](https://img.shields.io/badge/coverage-92%25-brightgreen)](https://github.com/everanium/selene-c)
[![License: Apache-2.0 / MIT](https://img.shields.io/badge/License-Apache_2.0_OR_MIT-blue.svg)](#license)

---

## Architecture

`libselene` implements SELENE-1, SELENE-3, and SELENE-5 with zero external library dependencies and zero dynamic heap allocations:

- **3-Smooth Cyclotomic Ring Phi_864(X) and 7-Layer 288-Point NTT**: Over Phi_864(X) = X^288 - X^144 + 1 (n = phi(864) = 288 = 12 * 24) and prime q = 3457 = 1 + 4 * 864 = 1 + 2^7 * 3^3, the ring splits completely into 288 linear slots via one Phi_6 trinomial split, four radix-2 layers (144 -> 9), and two radix-3 layers (9 -> 1), reducing ring multiplication to 288 pointwise products modulo 3457.
- **Normative Zero-DIV Pure-int32 Hexacode Leech CVP Decoder**: Lifts noisy w in Z_3457^24 to integer target T_(2k) = 4 * (w_(2k) + w_(2k+1)) and T_(2k+1) = 4 * (w_(2k) - w_(2k+1)), computes nearest coset quotients via signed 32-bit SplitRank reciprocal qi = ((num + 6914) * 38825 + 3564) >> 29 (exhaustively exact across all 41,476 reachable inputs and all 82,969 contiguous integers in [-41484..+41484]), evaluates the 4-state Miracle Octad Generator / 64-codeword GF(4) Hexacode pull-schedule dynamic program, and selects the unique global minimum under the associative total order (dist2, cand_id).
- **Division-Free SplitRank Compression and SELENE-5 Lossless Encode12(u)**: For d < 12, Compress_d(x) uses 64-bit SplitRank reciprocal multiplication with a single branchless remainder borrow correction (exact across all 41,484 (d, x) pairs for d in 1..12). For SELENE-5 (du = 12), canonical coefficients u_i in [0..3456] are packed losslessly into 12 little-endian bits (c_u = 0) and reduced branchlessly modulo 3457 on decryption; any malformed ciphertext containing a non-canonical 12-bit slot in [3457..4095] cannot match canonical FO re-encryption output (< 3457) and deterministically triggers implicit rejection.
- **Multi-Architecture SIMD Dispatch, Portable C99 Packages, and Epilogue Zeroization**: Dispatches automatically at runtime across `avx512` (x86-64 AVX-512F/BW/DQ/VL + OS XSAVE ZMM), `avx2` (x86-64 AVX + AVX2 + BMI1 + OS XSAVE YMM), `arm64` (baseline ARMv8-A ASIMD/NEON), and portable 32/64-bit Big/Little-Endian C99 (`purec`), with 20 x86-64 and 10 ARM64 0-byte-frame GNU GAS kernels (`selene_amd64.S`, `selene_arm64.S`) deterministically translated to Microsoft MASM and ARMASM64 (`msvc/selene_amd64.asm`, `msvc/selene_arm64.asm`) plus self-contained portable C99 packages in `pqclean/` and `supercop/`. Every assembly kernel and public C entry point scrubs live vector registers, opmasks, volatile GPRs, and 48 KiB of software stack state before returning (`selene_zeroize_test`).

---

## Public API (`selene.h`)

See **[API.md](API.md)** for complete C99 type definitions, function prototypes, return codes, and zeroization guarantees.

| Category | Exported Symbols (`selene.h`) | Sizes | Summary |
| :--- | :--- | :---: | :--- |
| **[Constants & Sizes](API.md#1-types-structures-and-constants)** | `SELENE_VERSION*`, `SELENE_API`, `SELENE_Q`, `SELENE_N`, `SELENE{1,3,5}_PUBLIC_KEY_SIZE`, `SELENE{1,3,5}_CIPHERTEXT_SIZE`, `SELENE{1,3,5}_SECRET_KEY_SEED_SIZE`, `SELENE{1,3,5}_SHARED_SECRET_SIZE`, `SELENE{1,3,5}_COINS_SIZE` | 32–1,926 B | Version macros, visibility attributes, ring constants, and wire sizes |
| **[Dispatch, CSPRNG & Zeroize](API.md#2-runtime-dispatch-self-test-csprng-and-memory-zeroization)** | `selene_tier_t`, `selene_version`, `selene_tier{,_code,_supported}`, `selene_available_tiers`, `selene_set_tier{,_code}`, `selene_use_hardware_acceleration`, `selene_selftest`, `selene_zeroize`, `selene_randombytes` | — | Runtime ISA tier selection (`SELENE_FORCE_TIER` / `SELENE_TIER`), CAST self-test, OS CSPRNG, and DSE-resistant zeroization |
| **[Seed-Based One-Shot KEM](API.md#31-seed-based-one-shot-kem-api)** | `selene{1,3,5}_keygen{,_derand}`, `selene{1,3,5}_encaps{,_derand}`, `selene{1,3,5}_decaps_seed` | 64 B SK seed | Compact 64-byte secret seed (`d[32] \|\| z[32]`) KEM matching PQClean and SUPERCOP wire interfaces |
| **[Pre-Expanded KEM](API.md#32-pre-expanded-high-throughput-kem-api)** | `selene{1,3,5}_pk_t`, `selene{1,3,5}_sk_t`, `selene{1,3,5}_pk_parse`, `selene{1,3,5}_sk_expand`, `selene{1,3,5}_encaps_pk{,_derand}`, `selene{1,3,5}_decaps`, `selene{1,3,5}_sk_zeroize` | Cached RAM structs | Amortizes A^T matrix expansion, `h_pk` hashing, and `s_hat` NTT transform across repeated operations |
| **[Leech Primitives](API.md#4-low-level-leech-lattice-primitives)** | `selene_leech_encode_block`, `selene_leech_decode_block` | 24 b / 48 B | Constant-time 24-bit M_24 torus encoder and normative 0-DIV int32 Hexacode Leech CVP decoder |
| **[PQClean & SUPERCOP](API.md#5-pqclean-and-supercop-c99-packages-pqclean-supercop)** | `pqclean/crypto_kem/selene-{1,3,5}/clean/`, `supercop/crypto_kem/selene{1,3,5}/ref/` | 32–1,926 B | Self-contained portable C99 PQClean (`clean`) and SUPERCOP (eBACS `ref`) packages |

---

## Parameter Sets and Comparison with FIPS 203 ML-KEM

Common wire sizes across SELENE-1, SELENE-3, and SELENE-5: `SELENE_SECRET_KEY_SEED_SIZE` = 64 B (d[32] || z[32]), `SELENE_SHARED_SECRET_SIZE` = 32 B, `SELENE_COINS_SIZE` / `SELENE_MESSAGE_SIZE` = 33 B (264 bits across 11 M_24 blocks, 0 padding bits).

| Scheme | Cat | n | k | kn | q | eta_1 / eta_2 | du / dv | PK (B) | CT (B) | PK + CT (B) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | ---: | ---: | ---: |
| **ML-KEM-512** | 1 | 256 | 2 | 512 | 3329 | 3 / 2 | 10 / 4 | 800 | 768 | 1,568 |
| **SELENE-1** | **1** | **288** | **2** | **576** | **3457** | **2 / 2** | **10 / 3** | **896** | **819** | **1,715** |
| **ML-KEM-768** | 3 | 256 | 3 | 768 | 3329 | 2 / 2 | 10 / 4 | 1,184 | 1,088 | 2,272 |
| **SELENE-3** | **3** | **288** | **3** | **864** | **3457** | **2 / 2** | **10 / 5** | **1,328** | **1,245** | **2,573** |
| **ML-KEM-1024** | 5 | 256 | 4 | 1024 | 3329 | 2 / 2 | 11 / 5 | 1,568 | 1,568 | 3,136 |
| **SELENE-5** | **5** | **288** | **4** | **1152** | **3457** | **2 / 2** | **12\* / 6** | **1,760** | **1,926** | **3,686** |

| Scheme | Cat | beta_primal | Core-SVP C (0.292*b) | Core-SVP Q (0.265*b) | Q (0.257*b) | Dual C | Certified Joint DFR |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **ML-KEM-512** | 1 | 406 | 118.6 | 107.6 | 104.3 | 117.0 | 2^-138.80 |
| **SELENE-1** | **1** | **439** | **128.2** | **116.3** | **112.8** | **126.7** | **<= 2^-148.34** |
| **ML-KEM-768** | 3 | 624 | 182.2 | 165.4 | 160.4 | 180.2 | 2^-164.80 |
| **SELENE-3** | **3** | **713** | **208.2** | **188.9** | **183.2** | **206.2** | **<= 2^-200.22** |
| **ML-KEM-1024** | 5 | 874 | 255.2 | 231.6 | 224.6 | 252.6 | 2^-174.80 |
| **SELENE-5** | **5** | **996** | **290.8** | **263.9** | **256.0** | **288.2** | **<= 2^-267.97** |

(In SELENE-5, 12* denotes lossless 12-bit Encode12(u) encoding of canonical coefficients in [0..3456] with zero compression noise c_u = 0.)

### Unified 7-Oracle SHAKE256 Schedule

| Oracle | Absorbed Byte Input | Output Length | Role |
| :--- | :--- | :---: | :--- |
| **1. G** | `"SELENE-v1-G"` \|\| byte(id) \|\| d[32] | 64 B | Expands keygen seed d -> (rho[32], sigma[32]) |
| **2. MAT** | `"SELENE-v1-MAT"` \|\| byte(id) \|\| byte(j) \|\| byte(i) \|\| rho[32] | XOF stream | Rejection-samples uniform NTT matrix entry A_hat[i][j] |
| **3. CBD** | `"SELENE-v1-CBD"` \|\| byte(id) \|\| byte(nonce) \|\| seed[32] | 144 B | Constant-time CBD_2 noise polynomial (4 bits/coeff * 288) |
| **4. PK** | `"SELENE-v1-PK"` \|\| byte(id) \|\| pk[pk_bytes] | 32 B | Public-key transcript digest h_pk |
| **5. H** | `"SELENE-v1-H"` \|\| byte(id) \|\| m[33] \|\| h_pk[32] | 64 B | Derives (k_bar[32], pke_coins[32]) from 33-byte FO message m |
| **6. KDF** | `"SELENE-v1-KDF"` \|\| byte(id) \|\| k_bar[32] \|\| ct[ct_bytes] | 32 B | Derives shared secret ss on valid ciphertext |
| **7. REJ** | `"SELENE-v1-REJ"` \|\| byte(id) \|\| z[32] \|\| ct[ct_bytes] | 32 B | Derives implicit-rejection output ss_rej on malformed ciphertext |

---

## Benchmarks

Single-core latency in microseconds (µs/op, plus hardware TSC cycle counts on x86-64) measured via `python3 scripts/run_bench.py` (GCC 16.2 `-O3` on x86-64, GCC 15.2 `-O3` on ARM64; 0 heap allocations across all operations):

### 1. x86-64 — Intel Core i7-11700K (Rocket Lake, 3.60 GHz, x86_64 Linux)

| Operation | `purec` (µs) | `avx2` (µs) | `avx512` (µs / cycles) | Speedup (`avx512` vs `purec`) |
| :--- | ---: | ---: | ---: | :---: |
| **SELENE-1 KeyGen** | 27.3 | 6.3 | **5.3** (18,954 cyc) | 5.2x |
| **SELENE-1 Encaps (`selene1_pk_t`)** | 28.0 | 9.9 | **7.9** (28,467 cyc) | 3.5x |
| **SELENE-1 Encaps (raw pk bytes)** | 43.7 | 15.9 | **12.3** (44,413 cyc) | 3.6x |
| **SELENE-1 Decaps (`selene1_sk_t`)** | 1,115.9 | 100.2 | **51.4** (185,138 cyc) | 21.7x |
| **SELENE-1 DecapsSeed** | 1,148.5 | 110.3 | **57.8** (207,915 cyc) | 19.9x |
| **SELENE-3 KeyGen** | 49.8 | 13.1 | **10.0** (36,022 cyc) | 5.0x |
| **SELENE-3 Encaps (`selene3_pk_t`)** | 39.0 | 12.6 | **9.9** (35,701 cyc) | 3.9x |
| **SELENE-3 Encaps (raw pk bytes)** | 74.7 | 24.4 | **18.9** (68,154 cyc) | 4.0x |
| **SELENE-3 Decaps (`selene3_sk_t`)** | 1,128.6 | 104.1 | **54.8** (197,254 cyc) | 20.6x |
| **SELENE-3 DecapsSeed** | 1,183.8 | 119.9 | **66.8** (240,542 cyc) | 17.7x |
| **SELENE-5 KeyGen** | 78.3 | 17.8 | **14.0** (50,234 cyc) | 5.6x |
| **SELENE-5 Encaps (`selene5_pk_t`)** | 50.7 | 15.0 | **11.7** (42,162 cyc) | 4.3x |
| **SELENE-5 Encaps (raw pk bytes)** | 104.2 | 31.9 | **25.2** (90,594 cyc) | 4.1x |
| **SELENE-5 Decaps (`selene5_sk_t`)** | 1,141.3 | 107.7 | **59.1** (212,803 cyc) | 19.3x |
| **SELENE-5 DecapsSeed** | 1,230.4 | 130.0 | **76.6** (275,725 cyc) | 16.1x |
| `KeccakF1600` (ns / cycles) | 587.0 ns | 396.5 ns | **239.2 ns** (861 cyc) | 2.5x |
| `NTT288` / `InvNTT288` | 2.04 / 2.22 | 0.26 / 0.29 | **0.19 / 0.21** (685 / 770 cyc) | 10.7x / 10.6x |
| `LeechDecode24` | 97.7 | 7.72 | **3.71** (13,358 cyc) | 26.3x |

### 2. ARM64 — AWS Graviton4 (c8g.4xlarge, Neoverse-V2, aarch64 Linux)

| Operation | `purec` (µs) | `arm64` NEON (µs) | Speedup (`arm64` vs `purec`) |
| :--- | ---: | ---: | :---: |
| **SELENE-1 KeyGen** | 25.4 | **15.3** | 1.7x |
| **SELENE-1 Encaps (`selene1_pk_t`)** | 24.4 | **18.7** | 1.3x |
| **SELENE-1 Encaps (raw pk bytes)** | 40.7 | **31.2** | 1.3x |
| **SELENE-1 Decaps (`selene1_sk_t`)** | 1,342.7 | **166.3** | 8.1x |
| **SELENE-1 DecapsSeed** | 1,371.6 | **185.1** | 7.4x |
| **SELENE-3 KeyGen** | 46.9 | **29.5** | 1.6x |
| **SELENE-3 Encaps (`selene3_pk_t`)** | 33.7 | **25.8** | 1.3x |
| **SELENE-3 Encaps (raw pk bytes)** | 66.7 | **50.0** | 1.3x |
| **SELENE-3 Decaps (`selene3_sk_t`)** | 1,355.8 | **175.7** | 7.7x |
| **SELENE-3 DecapsSeed** | 1,412.5 | **210.4** | 6.7x |
| **SELENE-5 KeyGen** | 74.4 | **45.1** | 1.6x |
| **SELENE-5 Encaps (`selene5_pk_t`)** | 43.1 | **32.4** | 1.3x |
| **SELENE-5 Encaps (raw pk bytes)** | 99.0 | **69.7** | 1.4x |
| **SELENE-5 Decaps (`selene5_sk_t`)** | 1,369.5 | **185.9** | 7.4x |
| **SELENE-5 DecapsSeed** | 1,456.5 | **238.4** | 6.1x |
| `KeccakF1600` (ns) | 629.5 ns | **619.7 ns** | 1.02x |
| `NTT288` / `InvNTT288` | 1.48 / 1.42 | **0.84 / 0.91** | 1.8x / 1.6x |
| `LeechDecode24` | 119.4 | **12.7** | 9.4x |

### 3. Reference Comparison with FIPS 203 ML-KEM Implementations

Single-core derandomized KEM latency in microseconds (µs/op, `CLOCK_MONOTONIC`) comparing `selene-c` against upstream `pq-crystals/kyber` (`ref` and `avx2`) and PQCA `pq-code-package/mlkem-native` (portable C, x86-64 `avx2`, and ARM64 NEON) under identical compiler settings (`—` denotes an unimplemented API shape or unimplemented ISA tier):

**x86-64 Hardware SIMD Tiers — Intel Core i7-11700K (Rocket Lake, 3.60 GHz, GCC 16.2 `-O3`)**

| Category & Operation | kyber avx2 | kyber avx512 | mlkem-native avx2 | mlkem-native avx512\* | selene-c avx2 | selene-c avx512 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Cat 1 KeyGen** (64 B seed) | 5.3 | — | 5.1 | **4.1** | 6.3 | 5.3 |
| **Cat 1 Encaps** (parsed PK) | — | — | — | — | 9.9 | **7.9** |
| **Cat 1 Encaps** (raw PK) | 5.8 | — | 5.5 | **4.4** | 15.9 | 12.3 |
| **Cat 1 Decaps** (expanded SK) | 6.5 | — | 7.4 | **5.9** | 100.2 | 51.4 |
| **Cat 1 DecapsSeed** (64 B seed) | 12.1 | — | 12.4 | **10.2** | 110.3 | 57.8 |
| **Cat 3 KeyGen** (64 B seed) | 9.2 | — | 8.0 | **6.3** | 13.1 | 10.0 |
| **Cat 3 Encaps** (parsed PK) | — | — | — | — | 12.6 | **9.9** |
| **Cat 3 Encaps** (raw PK) | 9.2 | — | 8.5 | **6.8** | 24.4 | 18.9 |
| **Cat 3 Decaps** (expanded SK) | 10.1 | — | 11.3 | **9.0** | 104.1 | 54.8 |
| **Cat 3 DecapsSeed** (64 B seed) | 19.6 | — | 19.2 | **15.4** | 119.9 | 66.8 |
| **Cat 5 KeyGen** (64 B seed) | 13.5 | — | 12.0 | **9.2** | 17.8 | 14.0 |
| **Cat 5 Encaps** (parsed PK) | — | — | — | — | 15.0 | **11.7** |
| **Cat 5 Encaps** (raw PK) | 13.7 | — | 12.8 | **9.6** | 31.9 | 25.2 |
| **Cat 5 Decaps** (expanded SK) | 15.0 | — | 16.3 | **12.4** | 107.7 | 59.1 |
| **Cat 5 DecapsSeed** (64 B seed) | 28.6 | — | 29.9 | **21.3** | 130.0 | 76.6 |

**x86-64 Portable C Tiers — Intel Core i7-11700K (Rocket Lake, 3.60 GHz, GCC 16.2 `-O3`)**

| Category & Operation | kyber ref | mlkem-native C | selene-c purec |
| :--- | ---: | ---: | ---: |
| **Cat 1 KeyGen / EncapsPK / EncapsRaw** | 23.1 / — / 28.7 | **14.9** / — / **18.4** | 27.3 / **28.0** / 43.7 |
| **Cat 1 Decaps / DecapsSeed** | 37.7 / 61.6 | **22.9 / 38.8** | 1,115.9 / 1,148.5 |
| **Cat 3 KeyGen / EncapsPK / EncapsRaw** | 36.8 / — / 43.7 | **23.4** / — / **27.1** | 49.8 / **39.0** / 74.7 |
| **Cat 3 Decaps / DecapsSeed** | 55.7 / 92.8 | **33.3 / 57.4** | 1,128.6 / 1,183.8 |
| **Cat 5 KeyGen / EncapsPK / EncapsRaw** | 55.9 / — / 64.3 | **36.8** / — / **41.2** | 78.3 / **50.7** / 104.2 |
| **Cat 5 Decaps / DecapsSeed** | 79.5 / 135.4 | **48.5 / 87.7** | 1,141.3 / 1,230.4 |

**ARM64 Portable & NEON Tiers — AWS Graviton4 (c8g.4xlarge, Neoverse-V2, GCC 15.2 `-O3`)**

| Category & Operation | kyber ref | kyber arm64 | mlkem-native C | mlkem-native arm64\*\* | selene-c purec | selene-c arm64 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Cat 1 KeyGen** (64 B seed) | 19.1 | — | 12.7 | **6.1 (5.8)** | 25.4 | 15.3 |
| **Cat 1 Encaps** (parsed PK) | — | — | — | — | 24.4 | **18.7** |
| **Cat 1 Encaps** (raw PK) | 24.4 | — | 15.0 | **6.9 (6.6)** | 40.7 | 31.2 |
| **Cat 1 Decaps** (expanded SK) | 32.0 | — | 18.9 | **8.9 (8.6)** | 1,342.7 | 166.3 |
| **Cat 1 DecapsSeed** (64 B seed) | 51.3 | — | 31.5 | **15.0 (14.4)** | 1,371.6 | 185.1 |
| **Cat 3 KeyGen** (64 B seed) | 32.5 | — | 20.9 | **10.2 (9.9)** | 46.9 | 29.5 |
| **Cat 3 Encaps** (parsed PK) | — | — | — | — | 33.7 | **25.8** |
| **Cat 3 Encaps** (raw PK) | 39.4 | — | 23.3 | **10.9 (10.4)** | 66.7 | 50.0 |
| **Cat 3 Decaps** (expanded SK) | 49.6 | — | 28.5 | **13.9 (14.0)** | 1,355.8 | 175.7 |
| **Cat 3 DecapsSeed** (64 B seed) | 81.7 | — | 49.4 | **24.2 (23.2)** | 1,412.5 | 210.4 |
| **Cat 5 KeyGen** (64 B seed) | 54.0 | — | 33.6 | **15.9 (15.0)** | 74.4 | 45.1 |
| **Cat 5 Encaps** (parsed PK) | — | — | — | — | 43.1 | **32.4** |
| **Cat 5 Encaps** (raw PK) | 59.5 | — | 36.8 | **17.0 (16.1)** | 99.0 | 69.7 |
| **Cat 5 Decaps** (expanded SK) | 72.0 | — | 43.5 | **21.3 (20.2)** | 1,369.5 | 185.9 |
| **Cat 5 DecapsSeed** (64 B seed) | 125.4 | — | 77.2 | **37.2 (35.3)** | 1,456.5 | 238.4 |

Notes on architectural scope and standalone benchmark isolation:
- (\*) `mlkem-native` has no 512-bit AVX-512 polynomial/NTT backend; its `avx512` build pairs 256-bit AVX2 polynomial arithmetic with EVEX-256 Keccak-f[1600]. (\*\*) On ARM64, `mlkem-native` values report baseline ARMv8-A NEON (with ARMv8.4-A FEAT_SHA3 in parentheses), whereas `selene-c` `arm64` targets baseline ARMv8.0-A ASIMD/NEON without requiring FEAT_SHA3 (`pq-crystals/kyber` provides neither `avx512` nor `arm64`).
- Neither upstream C ML-KEM package exposes a pre-parsed public-key struct (re-expanding A^T and re-hashing PK on every encapsulation) or persists a 64-byte secret key seed as its primary wire format (1,632 / 2,400 / 3,168 B serialized SK). Every `selene-c` timing also includes scrubbing 48 KiB of software stack plus SIMD, opmask, and volatile GPRs (~1.0–1.5 µs per call), while Decaps executes 11 constant-time 24D Hexacode Leech lattice CVP decodings (11 x 3.71 µs = 40.8 µs on `avx512`, 11 x 12.7 µs = 139.7 µs on `arm64`) to fund +9.6 to +35.6 Core-SVP bits and DFR <= 2^-148.34 to 2^-267.97.
- Upstream ML-KEM C packages select parameter sets (512 / 768 / 1024) and ISA backends at compile time across separate builds rather than a single runtime-dispatched library, and are intentionally omitted from this repository to keep `selene-c` 100% self-contained with zero third-party code or external dependencies.

---

## Security Scope and Physical Side-Channel Note

- **Software Constant-Time vs. Physical Side Channels**: Division-free SplitRank arithmetic, zero secret-dependent branches or array lookups across the 288-point NTT, `CBD_2` sampler, and 32-bit Hexacode Leech CVP decoder, unconditional Fujisaki-Okamoto re-encryption, and post-call stack/register scrubbing defend against software timing and cache-access observers. Physical differential power or electromagnetic (DPA/EMA) resistance on embedded targets requires hardware countermeasures or Boolean/arithmetic masking.
- **3-Smooth Cyclotomic Ring Structure and QROM Reduction**: SELENE operates over Q(zeta_864) (X^288 - X^144 + 1) at module ranks k in {2, 3, 4} and small prime modulus q = 3457, outside the overstretched NTRU regime targeted by subfield attacks, while the Phi_864 trinomial embedding spectrum ({1/2, 3/2}) is absorbed directly into the certified joint-convolution DFR bounds. IND-CCA2 security follows the Hofheinz-Hovelmanns-Kiltz FO^(not-perp) reduction in the QROM over FIPS 202 SHAKE256.

---

## Reproduce

### 1. Build & Run Complete Verification Suite (`make`)

```bash
# Build libselene.a, libselene.so, selene_test, selene_zeroize_test and run KATs + Voronoi ties + PQClean + SUPERCOP + concurrency + zeroization + ELF & ASM epilogue gates:
make test

# Run multi-tier benchmarks across all supported dispatch tiers on the current host:
python3 scripts/run_bench.py

# Benchmark or test a specific execution tier ("purec", "avx2", "avx512", "arm64"):
./selene_test --bench --tier=purec
SELENE_FORCE_TIER=purec ./selene_test && SELENE_FORCE_TIER=purec ./selene_zeroize_test

# Run cross-language Go <-> C tier-by-tier and Cartesian-product KAT parity verification:
make cross-kat

# Run static analysis suite (gcc -fanalyzer, clang-tidy, cppcheck, flawfinder):
make lint

# Run dynamic sanitizers (GCC/Clang ASan+UBSan, Clang MSan, Clang TSan, Valgrind Helgrind/DRD/Memcheck):
make test-sanitizers

# Run cross-architecture emulation across all 9 QEMU targets (aarch64, riscv64, s390x BE, ppc64le, arm, i386, mips64 BE, mips BE, loongarch64):
make test-qemu

# Cross-compile and verify Windows x64 MinGW-w64 binaries (-lbcrypt):
make test-mingw
```

### 2. Build & Test with CMake

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
```

---

## Usage Example

Compile and link against `selene.h` and `libselene.a` (or `-L. -lselene`; on Windows MinGW/MSVC link `-lbcrypt` / `bcrypt.lib`):

```bash
make libselene.a
cc -std=c99 -O3 -I. example.c libselene.a -o example
./example
```

```c
#include "selene.h"
#include <stdio.h>
#include <string.h>

int main(void) {
    uint8_t pk_bytes[SELENE1_PUBLIC_KEY_SIZE];
    uint8_t dk_seed[SELENE1_SECRET_KEY_SEED_SIZE];
    uint8_t ct[SELENE1_CIPHERTEXT_SIZE];
    uint8_t ss_sender[SELENE1_SHARED_SECRET_SIZE];
    uint8_t ss_receiver[SELENE1_SHARED_SECRET_SIZE];
    selene1_pk_t pk;
    selene1_sk_t sk;
    int ok = 0;

    if (selene_selftest() != 0) {
        return 1;
    }

    /* 1. Generate compact 64-byte secret seed (d[32] || z[32]) + public key */
    if (selene1_keygen(pk_bytes, dk_seed) != 0) {
        return 1;
    }

    /* 2. Parse canonical public key & pre-expand secret key for fast repeated operations */
    if (selene1_pk_parse(&pk, pk_bytes) != 0 || selene1_sk_expand(&sk, dk_seed) != 0) {
        selene_zeroize(dk_seed, sizeof(dk_seed));
        return 1;
    }

    /* 3. Encapsulate and decapsulate 256-bit shared secret */
    if (selene1_encaps_pk(ct, ss_sender, &pk) == 0 &&
        selene1_decaps(ss_receiver, ct, &sk) == 0 &&
        memcmp(ss_sender, ss_receiver, sizeof(ss_sender)) == 0) {
        ok = 1;
    }

    printf("SELENE %s [%s]: shared secret match = %d\n", selene_version(), selene_tier(), ok);

    /* 4. Zeroize all secret material before exit */
    selene1_sk_zeroize(&sk);
    selene_zeroize(dk_seed, sizeof(dk_seed));
    selene_zeroize(ss_sender, sizeof(ss_sender));
    selene_zeroize(ss_receiver, sizeof(ss_receiver));
    return ok ? 0 : 1;
}
```

---

## References

1. **Sphere Packings, Lattices and Groups & Maximum-Likelihood Soft Decision Decoding of Binary Block Codes and the Leech Lattice**
   John H. Conway, Neil J. A. Sloane, Grundlehren der mathematischen Wissenschaften, vol. 290, 3rd ed., Springer, 1999; and Alexander Vardy, Yair Be'ery, IEEE Transactions on Information Theory, vol. 39, no. 4, pp. 1435–1444, 1993.

2. **On Ideal Lattices and Learning with Errors over Rings**
   Vadim Lyubashevsky, Chris Peikert, Oded Regev.
   Advances in Cryptology — EUROCRYPT 2010, LNCS vol. 6110, pp. 1–23, and Journal of the ACM, vol. 60, no. 6, Article 43, 2013.

3. **Module-Lattice-Based Key-Encapsulation Mechanism Standard (ML-KEM)**
   National Institute of Standards and Technology (NIST).
   Federal Information Processing Standards Publication 203 (FIPS 203), August 2024, [doi:10.6028/NIST.FIPS.203](https://doi.org/10.6028/NIST.FIPS.203).

4. **A Modular Analysis of the Fujisaki-Okamoto Transformation**
   Dennis Hofheinz, Kathrin Hovelmanns, Eike Kiltz.
   Theory of Cryptography Conference (TCC 2017), Part I, LNCS vol. 10677, pp. 341–371, [IACR ePrint 2017/604](https://eprint.iacr.org/2017/604).

5. **SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions**
   National Institute of Standards and Technology (NIST).
   Federal Information Processing Standards Publication 202 (FIPS 202), August 2015, [doi:10.6028/NIST.FIPS.202](https://doi.org/10.6028/NIST.FIPS.202).

---

## Release Verification

Release tags, commits, and `SHA256SUMS` manifests (`SHA256SUMS.sig`) are signed with the project Ed25519 signing key:

- **Public key:** `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNXVn74pDakH4cj6+Qk5uDVFASGfPL4XdDihoeOlp/F andrew@encloud.blue`
- **Fingerprint:** `SHA256:Fo2/bsjgnGr4KtJZgr83Q4NE/ZGeY7dTOx7vzukqvAo`

```sh
printf 'andrew@encloud.blue ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNXVn74pDakH4cj6+Qk5uDVFASGfPL4XdDihoeOlp/F\n' > /tmp/selene-c-allowed-signers
git -c gpg.ssh.allowedSignersFile=/tmp/selene-c-allowed-signers verify-tag <tag>
ssh-keygen -Y verify -f /tmp/selene-c-allowed-signers -I andrew@encloud.blue -n file -s SHA256SUMS.sig < SHA256SUMS
sha256sum --check SHA256SUMS
```

---

## License

Dual-licensed under either:
- [Apache License, Version 2.0](LICENSE-APACHE)
- [MIT License](LICENSE-MIT)

Copyright (c) 2026 Andrey Kuvshinov.
