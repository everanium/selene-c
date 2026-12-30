## Public API Reference (`selene.h`)

Complete ISO C99 / C11 / C++ (`extern "C"`) reference for all exported macros, constants, types, structures, functions, PQClean wrappers, and SUPERCOP (`eBACS`) wrappers in `libselene` ([`selene.h`](selene.h)).
For architecture details, parameter sets, security bounds, and build instructions, see [`README.md`](README.md).
Companion Go + Plan 9 Assembly library: **[`everanium/selene`](https://github.com/everanium/selene)**.

---

## Table of Contents

1. [Types, Structures, and Constants](#1-types-structures-and-constants)
2. [Runtime Dispatch, Self-Test, CSPRNG, and Memory Zeroization](#2-runtime-dispatch-self-test-csprng-and-memory-zeroization)
3. [Key-Encapsulation Mechanism APIs (`SELENE-1`, `SELENE-3`, `SELENE-5`)](#3-key-encapsulation-mechanism-apis-selene-1-selene-3-selene-5)
4. [Low-Level Leech Lattice Primitives](#4-low-level-leech-lattice-primitives)
5. [PQClean and SUPERCOP C99 Packages (`pqclean/`, `supercop/`)](#5-pqclean-and-supercop-c99-packages-pqclean-supercop)
6. [Zeroization, Canonicality, and ABI Guarantees](#6-zeroization-canonicality-and-abi-guarantees)
7. [Usage Examples](#7-usage-examples)

---

### 1. Types, Structures, and Constants

#### 1.1 Version & Visibility Macros

| Macro | Value | Description |
| :--- | :---: | :--- |
| `SELENE_VERSION` | `"0.1.0"` | Null-terminated semantic version string |
| `SELENE_VERSION_STRING` | `"0.1.0"` | Alias for `SELENE_VERSION` |
| `SELENE_VERSION_MAJOR` | `0` | Major version number |
| `SELENE_VERSION_MINOR` | `1` | Minor version number |
| `SELENE_VERSION_PATCH` | `0` | Patch version number |
| `SELENE_API` | platform-specific | Shared-library symbol export attribute (`__attribute__((visibility("default")))` or `__declspec(dllexport)`); `libselene.so` exports strictly `selene*` symbols |

#### 1.2 Algebraic and Wire-Size Constants

Common constants across all categories:
- `SELENE_Q` = 3457 (3-smooth NTT prime modulus 1 + 4 * 864)
- `SELENE_N` = 288 (ring degree phi(864) = 12 * 24 over X^288 - X^144 + 1)
- `SELENE_LEECH_BLOCKS` = 11, `SELENE_V_COEFFS` = 264 (11 * 24 reconciled Leech coordinates)
- `SELENE_SECRET_KEY_SEED_SIZE` (`SELENE_DK_SEED_SIZE`) = 64 (d[32] || z[32])
- `SELENE_SHARED_SECRET_SIZE` (`SELENE_SS_SIZE`) = 32
- `SELENE_COINS_SIZE` (`SELENE_MESSAGE_SIZE`) = 33 (264 bits across 11 Leech blocks, zero padding bits)
- `SELENE_PK_DIGEST_SIZE` = 32, `SELENE_RHO_SIZE` = 32

| Macro (N in {1, 3, 5}) | SELENE-1 | SELENE-3 | SELENE-5 | Description |
| :--- | :---: | :---: | :---: | :--- |
| `SELENEN_K` | 2 | 3 | 4 | Module rank k (kn in {576, 864, 1152}) |
| `SELENEN_DU` | 10 | 10 | 12 | Ciphertext u bit width per coefficient (12 is lossless Encode12(u)) |
| `SELENEN_DV` | 3 | 5 | 6 | Ciphertext v bit width per coordinate across 264 coordinates |
| `SELENEN_U_POLY_BYTES` | 360 | 360 | 432 | Packed byte length of a single `u[i]` polynomial |
| `SELENEN_U_BYTES` | 720 | 1080 | 1728 | Packed byte length of vector `u[0..k-1]` (k * `U_POLY_BYTES`) |
| `SELENEN_V_BYTES` | 99 | 165 | 198 | Packed byte length of reconciled Leech ciphertext `v[0..263]` |
| `SELENEN_PUBLIC_KEY_SIZE` (`SELENEN_PK_SIZE`) | 896 | 1328 | 1760 | Serialized public key size (`t_hat[432 * k]` \|\| `rho[32]`) |
| `SELENEN_CIPHERTEXT_SIZE` (`SELENEN_CT_SIZE`) | 819 | 1245 | 1926 | Serialized ciphertext size (`u[U_BYTES]` \|\| `v[V_BYTES]`) |
| `SELENEN_SECRET_KEY_SEED_SIZE` (`SELENEN_DK_SEED_SIZE`) | 64 | 64 | 64 | Compact decapsulation key seed size (d[32] \|\| z[32]) |
| `SELENEN_SHARED_SECRET_SIZE` (`SELENEN_SS_SIZE`) | 32 | 32 | 32 | Encapsulated shared secret size |
| `SELENEN_COINS_SIZE` (`SELENEN_ENCAPS_COINS_SIZE`) | 33 | 33 | 33 | Deterministic encapsulation randomness size (`SELENEN_MESSAGE_SIZE`) |

#### 1.3 Dispatch Tier Enumeration (`selene_tier_t`)

| Enumerator | Value | Canonical String | Accepted Aliases (`selene_set_tier`) | Hardware Requirement |
| :--- | :---: | :---: | :--- | :--- |
| `SELENE_TIER_AUTO` | `0` | (auto-select) | `""`, `"auto"` | Selects highest supported hardware tier |
| `SELENE_TIER_PUREC` | `1` | `"purec"` | `"purec"`, `"purego"`, `"scalar"`, `"gpr"` | Portable constant-time C99 (always available) |
| `SELENE_TIER_AVX2` | `2` | `"avx2"` | `"avx2"`, `"vex"` | `x86-64` `SSE4.1 + AVX + AVX2 + BMI1` + OS XSAVE YMM |
| `SELENE_TIER_AVX512` | `3` | `"avx512"` | `"avx512"`, `"evex"` | `x86-64` `AVX-512F/BW/DQ/VL` + OS XSAVE ZMM |
| `SELENE_TIER_ARM64` | `4` | `"arm64"` | `"arm64"`, `"neon"`, `"asimd"`, `"armcrypto"`, `"sve"`, `"sve2"` | `ARM64` baseline ARMv8-A `ASIMD` (`NEON`) |

Environment variables checked at startup (in priority order): `SELENE_FORCE_TIER`, `SELENE_TIER`.

#### 1.4 Pre-Expanded Key Structures (`selene{1,3,5}_pk_t`, `selene{1,3,5}_sk_t`)

Value-type structs (containing zero heap pointers; safe to allocate statically, on the stack, or on the heap and share concurrently across reader threads once initialized):
- `selene{1,3,5}_pk_t`: Caches strictly validated `t_hat[K][288]` (all coefficients < 3457), transposed NTT matrix `a_t[K][4][288]`, public matrix seed `rho[32]`, transcript digest `h_pk[32]`, and serialized `pk_bytes[PK_SIZE]`.
- `selene{1,3,5}_sk_t`: Embeds `selene{1,3,5}_pk_t pub`, secret NTT vector `s_hat[K][288]`, and implicit-rejection key `z[32]`. Scrub via `selene{1,3,5}_sk_zeroize(&sk)` before disposal.

---

### 2. Runtime Dispatch, Self-Test, CSPRNG, and Memory Zeroization

| Function | C Prototype (`selene.h`) | Description |
| :--- | :--- | :--- |
| `selene_version` | `const char *selene_version(void)` | Returns `"0.1.0"` |
| `selene_tier` | `const char *selene_tier(void)` | Returns active dispatch tier name (`"avx512"`, `"avx2"`, `"arm64"`, or `"purec"`) |
| `selene_tier_code` | `selene_tier_t selene_tier_code(void)` | Returns active `selene_tier_t` value (`SELENE_TIER_PUREC`..`SELENE_TIER_ARM64`, matching Go `TierCode()`) |
| `selene_available_tiers` | `size_t selene_available_tiers(const char **out, size_t max_out)` | Populates `out[0..count-1]` with supported tier names on the host CPU (up to `max_out` entries) and returns total supported tier count (safe with `out == NULL`) |
| `selene_set_tier` | `int selene_set_tier(const char *name)` | Overrides active tier by name (case/whitespace-insensitive); returns `0` on success, `-1` if invalid or unsupported |
| `selene_set_tier_code` | `int selene_set_tier_code(selene_tier_t id)` | Overrides active tier by `selene_tier_t` (`SELENE_TIER_AUTO` restores auto-detection); returns `0` on success, `-1` if invalid or unsupported |
| `selene_tier_supported` | `bool selene_tier_supported(selene_tier_t tier)` | Returns `true` if `tier` is supported by the host CPU and OS SIMD state |
| `selene_use_hardware_acceleration` | `bool selene_use_hardware_acceleration(void)` | Returns `true` when hardware acceleration is supported and currently active (`selene_tier_code() != SELENE_TIER_PUREC`) |
| `selene_selftest` | `int selene_selftest(void)` | Deterministic Known-Answer Self-Test across FIPS 202 `SHAKE256`, 288-point NTT/InvNTT, Leech Voronoi 24-way tie KAT (`0x8852DB`), and `SELENE-1` KeyGen/Encaps/Decaps/Tamper (`0` on pass, `-1` on failure) |
| `selene_zeroize` | `void selene_zeroize(void *ptr, size_t len)` | DSE-resistant memory zeroization + caller-saved volatile register clobber (safe when `ptr == NULL` or `len == 0`) |
| `selene_randombytes` | `int selene_randombytes(uint8_t *buf, size_t len)` | Cross-platform OS CSPRNG (`getrandom` / `/dev/urandom`, `BCryptGenRandom`, `arc4random_buf`); returns `0` on success, `-1` on failure |

---

### 3. Key-Encapsulation Mechanism APIs (`SELENE-1`, `SELENE-3`, `SELENE-5`)

All `int`-returning KEM functions return `0` on success and `-1` on error (`NULL` pointer, non-canonical public key with any 12-bit coefficient >= 3457, or OS CSPRNG failure). On invalid public key or CSPRNG failure, `encaps` and `encaps_derand` zeroize `ct` and `ss` before returning `-1`. Decapsulation uses Fujisaki-Okamoto `FO^(not-perp)` implicit rejection: malformed or tampered ciphertexts return `0` and write `ss_rej = SHAKE256("SELENE-v1-REJ" || id || z[32] || ct)` into `ss` in constant time.

#### 3.1 Seed-Based One-Shot KEM API

For `N` in `{1, 3, 5}`:

| Function | C Prototype (`selene.h`) | Description |
| :--- | :--- | :--- |
| `seleneN_keygen_derand` | `int seleneN_keygen_derand(uint8_t pk[SELENEN_PUBLIC_KEY_SIZE], uint8_t dk_seed[64], const uint8_t seed[64])` | Deterministic keypair generation from a 64-byte `seed` (`d[32] \|\| z[32]`; `dk_seed` may alias `seed`) |
| `seleneN_keygen` | `int seleneN_keygen(uint8_t pk[SELENEN_PUBLIC_KEY_SIZE], uint8_t dk_seed[64])` | Randomized keypair generation sampling 64 bytes from `selene_randombytes` |
| `seleneN_encaps_derand` | `int seleneN_encaps_derand(uint8_t ct[SELENEN_CIPHERTEXT_SIZE], uint8_t ss[32], const uint8_t pk[SELENEN_PUBLIC_KEY_SIZE], const uint8_t coins[33])` | Validates strict < 3457 canonicality of `pk` and deterministically encapsulates `ss` using 33-byte `coins`; zeroizes `ct` and `ss` and returns `-1` if `pk` is non-canonical |
| `seleneN_encaps` | `int seleneN_encaps(uint8_t ct[SELENEN_CIPHERTEXT_SIZE], uint8_t ss[32], const uint8_t pk[SELENEN_PUBLIC_KEY_SIZE])` | Validates strict < 3457 canonicality of `pk`, samples 33 fresh bytes via `selene_randombytes`, and encapsulates `ss` |
| `seleneN_decaps_seed` | `int seleneN_decaps_seed(uint8_t ss[32], const uint8_t ct[SELENEN_CIPHERTEXT_SIZE], const uint8_t dk_seed[64])` | Expands `dk_seed`, decapsulates `ct` in constant time with unconditional FO re-encryption and raw-wire byte comparison, and scrubs temporary key state |

#### 3.2 Pre-Expanded High-Throughput KEM API

For `N` in `{1, 3, 5}`:

| Function | C Prototype (`selene.h`) | Description |
| :--- | :--- | :--- |
| `seleneN_pk_parse` | `int seleneN_pk_parse(seleneN_pk_t *out_pk, const uint8_t pk_bytes[SELENEN_PUBLIC_KEY_SIZE])` | Enforces strict < 3457 canonicality across all 288 * k 12-bit slots, expands `a_t` from `rho`, and caches `h_pk`; returns `-1` (and wipes `out_pk`) if non-canonical |
| `seleneN_sk_expand` | `int seleneN_sk_expand(seleneN_sk_t *out_sk, const uint8_t dk_seed[64])` | Expands `dk_seed` into cached `(pub, s_hat, z)` for high-throughput decapsulation |
| `seleneN_encaps_pk_derand` | `int seleneN_encaps_pk_derand(uint8_t ct[SELENEN_CIPHERTEXT_SIZE], uint8_t ss[32], const seleneN_pk_t *pk, const uint8_t coins[33])` | Deterministic encapsulation using a pre-parsed `seleneN_pk_t` (skips repeated `a_t` expansion and `h_pk` hashing) |
| `seleneN_encaps_pk` | `int seleneN_encaps_pk(uint8_t ct[SELENEN_CIPHERTEXT_SIZE], uint8_t ss[32], const seleneN_pk_t *pk)` | Randomized encapsulation using a pre-parsed `seleneN_pk_t` and `selene_randombytes` |
| `seleneN_decaps` | `int seleneN_decaps(uint8_t ss[32], const uint8_t ct[SELENEN_CIPHERTEXT_SIZE], const seleneN_sk_t *sk)` | Constant-time decapsulation using a pre-expanded `seleneN_sk_t` (thread-safe for concurrent readers sharing `const seleneN_sk_t *`) |
| `seleneN_sk_zeroize` | `void seleneN_sk_zeroize(seleneN_sk_t *sk)` | Scrubs all fields of `*sk` via `selene_zeroize` |

---

### 4. Low-Level Leech Lattice Primitives

| Function | C Prototype (`selene.h`) | Description |
| :--- | :--- | :--- |
| `selene_leech_encode_block` | `void selene_leech_encode_block(uint16_t out[24], uint32_t msg24)` | Encodes the low 24 bits of `msg24` via the 19-row HNF basis of M_24 / 4Z^24 onto {0, 864, 1729, 2593}^24 and scrubs temporary state |
| `selene_leech_decode_block` | `uint32_t selene_leech_decode_block(const uint16_t w[24])` | Branchlessly canonicalizes all 24 `uint16_t` coordinates in [0, 65535] modulo 3457 without division and decodes via the normative 32-bit Hexacode Leech CVP decoder with associative (dist2, cand_id) Voronoi tie-breaking (`0` if `w == NULL`) |

---

### 5. PQClean and SUPERCOP C99 Packages (`pqclean/`, `supercop/`)

Each `pqclean/` and `supercop/` directory contains a self-contained portable ISO C99 implementation (`api.h` and `kem.c`, plus `crypto_kem.h` in `supercop/`) including a portable `Keccak-f[1600]` permutation with zero external header dependencies beyond the C99 standard library.

#### 5.1 PQClean C99 Packages (`pqclean/crypto_kem/selene-{1,3,5}/clean/`)

| PQClean Directory | Primary Prefix (`<NS>`) | Alias Prefix (`<ALT_NS>`) | `CRYPTO_ALGNAME` | SK / PK / CT / SS / Coins |
| :--- | :--- | :--- | :---: | :---: |
| `pqclean/crypto_kem/selene-1/clean/` | `PQCLEAN_SELENE1_CLEAN` | `PQCLEAN_SELENE_1_CLEAN` | `"SELENE-1"` | 64 / 896 / 819 / 32 / 33 B |
| `pqclean/crypto_kem/selene-3/clean/` | `PQCLEAN_SELENE3_CLEAN` | `PQCLEAN_SELENE_3_CLEAN` | `"SELENE-3"` | 64 / 1,328 / 1,245 / 32 / 33 B |
| `pqclean/crypto_kem/selene-5/clean/` | `PQCLEAN_SELENE5_CLEAN` | `PQCLEAN_SELENE_5_CLEAN` | `"SELENE-5"` | 64 / 1,760 / 1,926 / 32 / 33 B |

Each `api.h` defines `_CRYPTO_SECRETKEYBYTES`, `_CRYPTO_PUBLICKEYBYTES`, `_CRYPTO_CIPHERTEXTBYTES`, `_CRYPTO_BYTES`, `_CRYPTO_COINSBYTES`, `_CRYPTO_ALGNAME`, `_CRYPTO_VERSION` (`"0.1.0"`), and 5 functions (`0` on success, `-1` on invalid public key):
```c
int <NS>_crypto_kem_keypair_derand(uint8_t *pk, uint8_t *sk, const uint8_t *coins);
int <NS>_crypto_kem_keypair(uint8_t *pk, uint8_t *sk);
int <NS>_crypto_kem_enc_derand(uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins);
int <NS>_crypto_kem_enc(uint8_t *ct, uint8_t *ss, const uint8_t *pk);
int <NS>_crypto_kem_dec(uint8_t *ss, const uint8_t *ct, const uint8_t *sk);
```
Define `PQCLEAN_HAS_RANDOMBYTES` when linking against PQClean's external `int randombytes(uint8_t *, size_t)`; otherwise an embedded OS CSPRNG fallback is compiled automatically.

#### 5.2 SUPERCOP (`eBACS`) C99 Packages (`supercop/crypto_kem/selene{1,3,5}/ref/`)

| SUPERCOP Directory | Interface | Parameter Set | SK / PK / CT / SS / Coins |
| :--- | :--- | :--- | :---: |
| `supercop/crypto_kem/selene1/ref/` | `crypto_kem` | `SELENE-1` | 64 / 896 / 819 / 32 / 33 B |
| `supercop/crypto_kem/selene3/ref/` | `crypto_kem` | `SELENE-3` | 64 / 1,328 / 1,245 / 32 / 33 B |
| `supercop/crypto_kem/selene5/ref/` | `crypto_kem` | `SELENE-5` | 64 / 1,760 / 1,926 / 32 / 33 B |

Each `api.h` defines `CRYPTO_SECRETKEYBYTES`, `CRYPTO_PUBLICKEYBYTES`, `CRYPTO_CIPHERTEXTBYTES`, `CRYPTO_BYTES`, `CRYPTO_VERSION` (`"0.1.0"`), and:
```c
int crypto_kem_keypair(unsigned char *pk, unsigned char *sk);
int crypto_kem_enc(unsigned char *c, unsigned char *k, const unsigned char *pk);
int crypto_kem_dec(unsigned char *k, const unsigned char *c, const unsigned char *sk);
```
Define `SUPERCOP_HAS_RANDOMBYTES` when linking against SUPERCOP's `void randombytes(unsigned char *, unsigned long long)`; otherwise an embedded OS CSPRNG fallback is compiled automatically.

---

### 6. Zeroization, Canonicality, and ABI Guarantees

1. **Strict Public-Key and Ciphertext Canonicality**: `seleneN_pk_parse`, `seleneN_encaps`, and `seleneN_encaps_derand` strictly enforce that every 12-bit public-key coefficient satisfies < 3457 across all 288 * k slots (576, 864, or 1,152 slots), zeroizing `ct` and `ss` and returning `-1` on non-canonical input. In SELENE-5 (du = 12), decapsulation reduces 12-bit u slots branchlessly modulo 3457, and unconditional FO re-encryption emits canonical < 3457 slots so any malformed ciphertext with a slot in [3457..4095] deterministically mismatches `ct` and triggers implicit rejection.
2. **Zero Dynamic Memory Allocation and Zero Hardware Division**: No function in `libselene` calls `malloc`, `calloc`, `realloc`, or `free`, and no compiled library object emits hardware integer division (`div`, `idiv`, `udiv`, `sdiv`) or floating-point instructions.
3. **Endianness & Word-Width Portability**: All byte/word serialization uses register-pure byte-shift Little-Endian helpers (`LE24` / `LE64`) with zero `__uint128_t` reliance, producing bit-identical outputs across 32-bit (`i386`, `arm`, `mips`, `riscv32`), 64-bit Little-Endian (`x86_64`, `aarch64`, `riscv64`, `ppc64le`, `loongarch64`), and 64-bit Big-Endian (`s390x`, `mips64`) targets.
4. **Post-Call Stack & Register Scrubbing**: Every public C entry point executes an isolated `noinline` body followed by 48 KiB volatile software stack scrubbing (`selene_wipe_c_stack`) and tier-gated SIMD/GPR register clearing (`selene_zeroize_test`).

---

### 7. Usage Examples

#### Seed-Based Deterministic & Randomized KEM (`SELENE-3`)

```c
#include "selene.h"

int example_seed_kem(void) {
    uint8_t pk[SELENE3_PUBLIC_KEY_SIZE];
    uint8_t dk_seed[SELENE3_SECRET_KEY_SEED_SIZE];
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE];
    uint8_t ss_enc[SELENE3_SHARED_SECRET_SIZE];
    uint8_t ss_dec[SELENE3_SHARED_SECRET_SIZE];
    int rc = -1;

    if (selene3_keygen(pk, dk_seed) == 0 &&
        selene3_encaps(ct, ss_enc, pk) == 0 &&
        selene3_decaps_seed(ss_dec, ct, dk_seed) == 0) {
        rc = 0;
    }

    selene_zeroize(dk_seed, sizeof(dk_seed));
    selene_zeroize(ss_enc, sizeof(ss_enc));
    selene_zeroize(ss_dec, sizeof(ss_dec));
    return rc;
}
```
