/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef SELENE_H
#define SELENE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(__clang__) && !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wc99-extensions"
#endif

#if !defined(SELENE_API)
#if defined(_WIN32) || defined(__CYGWIN__)
#if defined(SELENE_SHARED_EXPORTS)
#define SELENE_API __declspec(dllexport)
#else
#define SELENE_API
#endif
#elif (defined(__GNUC__) && __GNUC__ >= 4) || defined(__clang__)
#define SELENE_API __attribute__((visibility("default")))
#else
#define SELENE_API
#endif
#endif

/* =========================================================================
 * 1. Version, Algebraic Ring, and Wire-Size Constants
 * ========================================================================= */

#define SELENE_VERSION                     "0.1.0"
#define SELENE_VERSION_STRING              "0.1.0"
#define SELENE_VERSION_MAJOR               0
#define SELENE_VERSION_MINOR               1
#define SELENE_VERSION_PATCH               0

/* Cyclotomic ring Z_3457[X] / (X^288 - X^144 + 1) and Leech reconciliation */
#define SELENE_Q                        3457
#define SELENE_N                        288
#define SELENE_LEECH_BLOCKS             11
#define SELENE_V_COEFFS                 264

/* Common seed, coins, message, digest, and shared-secret sizes (bytes) */
#define SELENE_SECRET_KEY_SEED_SIZE     64
#define SELENE_DK_SEED_SIZE             64
#define SELENE_SHARED_SECRET_SIZE       32
#define SELENE_SS_SIZE                  32
#define SELENE_COINS_SIZE               33
#define SELENE_MESSAGE_SIZE             33
#define SELENE_PK_DIGEST_SIZE           32
#define SELENE_RHO_SIZE                 32

/* SELENE-1 (NIST Security Category 1: k = 2, kn = 576, DFR <= 2^-148.34) */
#define SELENE1_K                       2
#define SELENE1_DU                      10
#define SELENE1_DV                      3
#define SELENE1_U_POLY_BYTES            360
#define SELENE1_U_BYTES                 720
#define SELENE1_V_BYTES                 99
#define SELENE1_PUBLIC_KEY_SIZE         896
#define SELENE1_PK_SIZE                 896
#define SELENE1_CIPHERTEXT_SIZE         819
#define SELENE1_CT_SIZE                 819
#define SELENE1_SECRET_KEY_SEED_SIZE    64
#define SELENE1_DK_SEED_SIZE            64
#define SELENE1_SHARED_SECRET_SIZE      32
#define SELENE1_SS_SIZE                 32
#define SELENE1_COINS_SIZE              33
#define SELENE1_ENCAPS_COINS_SIZE       33
#define SELENE1_MESSAGE_SIZE            33

/* SELENE-3 (NIST Security Category 3: k = 3, kn = 864, DFR <= 2^-200.22) */
#define SELENE3_K                       3
#define SELENE3_DU                      10
#define SELENE3_DV                      5
#define SELENE3_U_POLY_BYTES            360
#define SELENE3_U_BYTES                 1080
#define SELENE3_V_BYTES                 165
#define SELENE3_PUBLIC_KEY_SIZE         1328
#define SELENE3_PK_SIZE                 1328
#define SELENE3_CIPHERTEXT_SIZE         1245
#define SELENE3_CT_SIZE                 1245
#define SELENE3_SECRET_KEY_SEED_SIZE    64
#define SELENE3_DK_SEED_SIZE            64
#define SELENE3_SHARED_SECRET_SIZE      32
#define SELENE3_SS_SIZE                 32
#define SELENE3_COINS_SIZE              33
#define SELENE3_ENCAPS_COINS_SIZE       33
#define SELENE3_MESSAGE_SIZE            33

/* SELENE-5 (NIST Security Category 5: k = 4, kn = 1152, DFR <= 2^-267.97) */
#define SELENE5_K                       4
#define SELENE5_DU                      12
#define SELENE5_DV                      6
#define SELENE5_U_POLY_BYTES            432
#define SELENE5_U_BYTES                 1728
#define SELENE5_V_BYTES                 198
#define SELENE5_PUBLIC_KEY_SIZE         1760
#define SELENE5_PK_SIZE                 1760
#define SELENE5_CIPHERTEXT_SIZE         1926
#define SELENE5_CT_SIZE                 1926
#define SELENE5_SECRET_KEY_SEED_SIZE    64
#define SELENE5_DK_SEED_SIZE            64
#define SELENE5_SHARED_SECRET_SIZE      32
#define SELENE5_SS_SIZE                 32
#define SELENE5_COINS_SIZE              33
#define SELENE5_ENCAPS_COINS_SIZE       33
#define SELENE5_MESSAGE_SIZE            33

/* =========================================================================
 * 2. CPU Dispatch, Tier Control, SelfTest, CSPRNG & Zeroize
 * ========================================================================= */

typedef enum {
    SELENE_TIER_AUTO   = 0,
    SELENE_TIER_PUREC  = 1,
    SELENE_TIER_AVX2   = 2,
    SELENE_TIER_AVX512 = 3,
    SELENE_TIER_ARM64  = 4
} selene_tier_t;

/* Returns the library semantic version string ("0.1.0"). */
SELENE_API const char *selene_version(void);

/* Returns the name of the active dispatch tier ("avx512", "avx2", "arm64",
 * or "purec"). */
SELENE_API const char *selene_tier(void);

/* Returns the active dispatch tier enum value. */
SELENE_API selene_tier_t selene_tier_code(void);

/* Populates out[0..count-1] with the names of all tiers supported on the
 * current CPU (up to max_out entries) and returns the total number of
 * supported tiers. Safe to call with out == NULL to query the count. */
SELENE_API size_t selene_available_tiers(const char **out, size_t max_out);

/* Overrides the active dispatch tier by name (case- and whitespace-insensitive:
 * "", "auto", "purego", "purec", "scalar", "gpr", "avx2", "vex", "avx512",
 * "evex", "arm64", "neon", "asimd", "armcrypto", "sve", "sve2").
 * Returns 0 on success, -1 if unsupported or invalid. */
SELENE_API int selene_set_tier(const char *name);

/* Overrides the active dispatch tier by enum code.
 * Returns 0 on success, -1 if unsupported or invalid. */
SELENE_API int selene_set_tier_code(selene_tier_t id);

/* Returns true if the specified tier is supported on the current CPU. */
SELENE_API bool selene_tier_supported(selene_tier_t tier);

/* Returns true if hardware acceleration is available and currently active
 * (i.e. selene_tier_code() != SELENE_TIER_PUREC). */
SELENE_API bool selene_use_hardware_acceleration(void);

/* Runs deterministic Known-Answer Self-Tests (CAST) across FIPS 202 SHAKE256,
 * 288-point NTT/InvNTT, Leech block encoding/decoding + Voronoi 24-way tie KAT,
 * and SELENE-1 encapsulation, decapsulation, and implicit rejection on the
 * active dispatch tier, zeroizing all temporary state before returning.
 * Returns 0 on success, -1 on failure. */
SELENE_API int selene_selftest(void);

/* Scrubs len bytes at ptr with zeros in a manner resistant to dead-store
 * elimination (DSE). Safe to call with ptr == NULL or len == 0. */
SELENE_API void selene_zeroize(void *ptr, size_t len);

/* Fills buf[0..len-1] with cryptographically secure random bytes from the OS
 * CSPRNG (getrandom / /dev/urandom, BCryptGenRandom, arc4random_buf).
 * Returns 0 on success, -1 on failure. */
SELENE_API int selene_randombytes(uint8_t *buf, size_t len);

/* =========================================================================
 * 3. Pre-Expanded Public & Secret Key Structures
 * ========================================================================= */

typedef struct {
    int16_t t_hat[SELENE1_K][SELENE_N];
    int16_t a_t[SELENE1_K][SELENE5_K][SELENE_N];
    uint8_t rho[SELENE_RHO_SIZE];
    uint8_t h_pk[SELENE_PK_DIGEST_SIZE];
    uint8_t pk_bytes[SELENE1_PUBLIC_KEY_SIZE];
} selene1_pk_t;

typedef struct {
    selene1_pk_t pub;
    int16_t s_hat[SELENE1_K][SELENE_N];
    uint8_t z[32];
} selene1_sk_t;

typedef struct {
    int16_t t_hat[SELENE3_K][SELENE_N];
    int16_t a_t[SELENE3_K][SELENE5_K][SELENE_N];
    uint8_t rho[SELENE_RHO_SIZE];
    uint8_t h_pk[SELENE_PK_DIGEST_SIZE];
    uint8_t pk_bytes[SELENE3_PUBLIC_KEY_SIZE];
} selene3_pk_t;

typedef struct {
    selene3_pk_t pub;
    int16_t s_hat[SELENE3_K][SELENE_N];
    uint8_t z[32];
} selene3_sk_t;

typedef struct {
    int16_t t_hat[SELENE5_K][SELENE_N];
    int16_t a_t[SELENE5_K][SELENE5_K][SELENE_N];
    uint8_t rho[SELENE_RHO_SIZE];
    uint8_t h_pk[SELENE_PK_DIGEST_SIZE];
    uint8_t pk_bytes[SELENE5_PUBLIC_KEY_SIZE];
} selene5_pk_t;

typedef struct {
    selene5_pk_t pub;
    int16_t s_hat[SELENE5_K][SELENE_N];
    uint8_t z[32];
} selene5_sk_t;

/* =========================================================================
 * 4. SELENE-1, SELENE-3, and SELENE-5 Key-Encapsulation Mechanism APIs
 *    All int-returning KEM functions return 0 on success and -1 on error.
 * ========================================================================= */

/* SELENE-1 */
SELENE_API int selene1_keygen_derand(
    uint8_t pk[SELENE1_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE1_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[SELENE1_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene1_keygen(
    uint8_t pk[SELENE1_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE1_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene1_encaps_derand(
    uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE1_PUBLIC_KEY_SIZE],
    const uint8_t coins[SELENE1_COINS_SIZE]);
SELENE_API int selene1_encaps(
    uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE1_PUBLIC_KEY_SIZE]);
SELENE_API int selene1_decaps_seed(
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[SELENE1_SECRET_KEY_SEED_SIZE]);

SELENE_API int selene1_pk_parse(
    selene1_pk_t *out_pk,
    const uint8_t pk_bytes[SELENE1_PUBLIC_KEY_SIZE]);
SELENE_API int selene1_sk_expand(
    selene1_sk_t *out_sk,
    const uint8_t dk_seed[SELENE1_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene1_encaps_pk(
    uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const selene1_pk_t *pk);
SELENE_API int selene1_encaps_pk_derand(
    uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const selene1_pk_t *pk,
    const uint8_t coins[SELENE1_COINS_SIZE]);
SELENE_API int selene1_decaps(
    uint8_t ss[SELENE1_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE1_CIPHERTEXT_SIZE],
    const selene1_sk_t *sk);
SELENE_API void selene1_sk_zeroize(selene1_sk_t *sk);

/* SELENE-3 */
SELENE_API int selene3_keygen_derand(
    uint8_t pk[SELENE3_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE3_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[SELENE3_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene3_keygen(
    uint8_t pk[SELENE3_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE3_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene3_encaps_derand(
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE3_PUBLIC_KEY_SIZE],
    const uint8_t coins[SELENE3_COINS_SIZE]);
SELENE_API int selene3_encaps(
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE3_PUBLIC_KEY_SIZE]);
SELENE_API int selene3_decaps_seed(
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[SELENE3_SECRET_KEY_SEED_SIZE]);

SELENE_API int selene3_pk_parse(
    selene3_pk_t *out_pk,
    const uint8_t pk_bytes[SELENE3_PUBLIC_KEY_SIZE]);
SELENE_API int selene3_sk_expand(
    selene3_sk_t *out_sk,
    const uint8_t dk_seed[SELENE3_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene3_encaps_pk(
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const selene3_pk_t *pk);
SELENE_API int selene3_encaps_pk_derand(
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const selene3_pk_t *pk,
    const uint8_t coins[SELENE3_COINS_SIZE]);
SELENE_API int selene3_decaps(
    uint8_t ss[SELENE3_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE3_CIPHERTEXT_SIZE],
    const selene3_sk_t *sk);
SELENE_API void selene3_sk_zeroize(selene3_sk_t *sk);

/* SELENE-5 */
SELENE_API int selene5_keygen_derand(
    uint8_t pk[SELENE5_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE5_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[SELENE5_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene5_keygen(
    uint8_t pk[SELENE5_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[SELENE5_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene5_encaps_derand(
    uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE5_PUBLIC_KEY_SIZE],
    const uint8_t coins[SELENE5_COINS_SIZE]);
SELENE_API int selene5_encaps(
    uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const uint8_t pk[SELENE5_PUBLIC_KEY_SIZE]);
SELENE_API int selene5_decaps_seed(
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[SELENE5_SECRET_KEY_SEED_SIZE]);

SELENE_API int selene5_pk_parse(
    selene5_pk_t *out_pk,
    const uint8_t pk_bytes[SELENE5_PUBLIC_KEY_SIZE]);
SELENE_API int selene5_sk_expand(
    selene5_sk_t *out_sk,
    const uint8_t dk_seed[SELENE5_SECRET_KEY_SEED_SIZE]);
SELENE_API int selene5_encaps_pk(
    uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const selene5_pk_t *pk);
SELENE_API int selene5_encaps_pk_derand(
    uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const selene5_pk_t *pk,
    const uint8_t coins[SELENE5_COINS_SIZE]);
SELENE_API int selene5_decaps(
    uint8_t ss[SELENE5_SHARED_SECRET_SIZE],
    const uint8_t ct[SELENE5_CIPHERTEXT_SIZE],
    const selene5_sk_t *sk);
SELENE_API void selene5_sk_zeroize(selene5_sk_t *sk);

/* =========================================================================
 * 5. Low-Level Half-Hadamard Leech Lattice (M_24 / Lambda_24) Primitives
 * ========================================================================= */

SELENE_API void selene_leech_encode_block(uint16_t out[24], uint32_t msg24);
SELENE_API uint32_t selene_leech_decode_block(const uint16_t w[24]);

#if defined(__clang__) && !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#pragma clang diagnostic pop
#endif

#ifdef __cplusplus
}
#endif

#endif /* SELENE_H */
