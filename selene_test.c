/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200809L /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif

#include "selene.h"
#include "selene_internal.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#define SELENE_HAS_PTHREAD_TEST 0
#else
#include <pthread.h>
#define SELENE_HAS_PTHREAD_TEST 1
#endif

/* =========================================================================
 * SUPERCOP & PQClean Self-Contained C99 Package Includes (Macro-Aliased)
 * ========================================================================= */

#define SELENE_EMBEDDED_IN_TEST 1

#define crypto_kem_keypair supercop_selene1_keypair
#define crypto_kem_enc     supercop_selene1_enc
#define crypto_kem_dec     supercop_selene1_dec
#include "supercop/crypto_kem/selene1/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION
#undef crypto_kem_SECRETKEYBYTES
#undef crypto_kem_PUBLICKEYBYTES
#undef crypto_kem_CIPHERTEXTBYTES
#undef crypto_kem_BYTES
#undef crypto_kem_PRIMITIVE
#undef crypto_kem_IMPLEMENTATION
#undef crypto_kem_VERSION

#define crypto_kem_keypair supercop_selene3_keypair
#define crypto_kem_enc     supercop_selene3_enc
#define crypto_kem_dec     supercop_selene3_dec
#include "supercop/crypto_kem/selene3/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION
#undef crypto_kem_SECRETKEYBYTES
#undef crypto_kem_PUBLICKEYBYTES
#undef crypto_kem_CIPHERTEXTBYTES
#undef crypto_kem_BYTES
#undef crypto_kem_PRIMITIVE
#undef crypto_kem_IMPLEMENTATION
#undef crypto_kem_VERSION

#define crypto_kem_keypair supercop_selene5_keypair
#define crypto_kem_enc     supercop_selene5_enc
#define crypto_kem_dec     supercop_selene5_dec
#include "supercop/crypto_kem/selene5/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION
#undef crypto_kem_SECRETKEYBYTES
#undef crypto_kem_PUBLICKEYBYTES
#undef crypto_kem_CIPHERTEXTBYTES
#undef crypto_kem_BYTES
#undef crypto_kem_PRIMITIVE
#undef crypto_kem_IMPLEMENTATION
#undef crypto_kem_VERSION

#include "pqclean/crypto_kem/selene-1/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */
#include "pqclean/crypto_kem/selene-3/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */
#include "pqclean/crypto_kem/selene-5/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */

/* =========================================================================
 * Test Utilities & Self-Contained FIPS 180-4 SHA-256 (for KAT Digests)
 * ========================================================================= */

static int g_failures = 0;
static volatile uint8_t g_bench_sink = 0U;

static void check_true(const char *label, int cond) {
    if (!cond) {
        (void)fprintf(stderr, "FAIL: %s\n", label);
        g_failures++;
    }
}

static uint8_t hex_nibble(char c) {
    if (c >= '0' && c <= '9') {
        return (uint8_t)(c - '0');
    }
    if (c >= 'a' && c <= 'f') {
        return (uint8_t)(10 + (c - 'a'));
    }
    if (c >= 'A' && c <= 'F') {
        return (uint8_t)(10 + (c - 'A'));
    }
    return 0U;
}

static void decode_hex(uint8_t *dst, const char *hex, size_t byte_len) {
    size_t i;
    for (i = 0U; i < byte_len; i++) {
        uint32_t hi = (uint32_t)hex_nibble(hex[2U * i]);
        uint32_t lo = (uint32_t)hex_nibble(hex[2U * i + 1U]);
        dst[i] = (uint8_t)((hi << 4U) | lo);
    }
}

static void print_hex_kv(const char *label, const uint8_t *buf, size_t len) {
    size_t i;
    printf("%s=", label);
    for (i = 0U; i < len; i++) {
        printf("%02x", (unsigned int)buf[i]);
    }
    printf("\n");
}

static uint32_t rotr32(uint32_t x, unsigned int n) {
    return (x >> n) | (x << (32U - n));
}

static void sha256_sum(uint8_t out[32], const uint8_t *msg, size_t len) {
    static const uint32_t k256[64] = {
        0x428a2f98U, 0x71374491U, 0xb5c0fbcfU, 0xe9b5dba5U,
        0x3956c25bU, 0x59f111f1U, 0x923f82a4U, 0xab1c5ed5U,
        0xd807aa98U, 0x12835b01U, 0x243185beU, 0x550c7dc3U,
        0x72be5d74U, 0x80deb1feU, 0x9bdc06a7U, 0xc19bf174U,
        0xe49b69c1U, 0xefbe4786U, 0x0fc19dc6U, 0x240ca1ccU,
        0x2de92c6fU, 0x4a7484aaU, 0x5cb0a9dcU, 0x76f988daU,
        0x983e5152U, 0xa831c66dU, 0xb00327c8U, 0xbf597fc7U,
        0xc6e00bf3U, 0xd5a79147U, 0x06ca6351U, 0x14292967U,
        0x27b70a85U, 0x2e1b2138U, 0x4d2c6dfcU, 0x53380d13U,
        0x650a7354U, 0x766a0abbU, 0x81c2c92eU, 0x92722c85U,
        0xa2bfe8a1U, 0xa81a664bU, 0xc24b8b70U, 0xc76c51a3U,
        0xd192e819U, 0xd6990624U, 0xf40e3585U, 0x106aa070U,
        0x19a4c116U, 0x1e376c08U, 0x2748774cU, 0x34b0bcb5U,
        0x391c0cb3U, 0x4ed8aa4aU, 0x5b9cca4fU, 0x682e6ff3U,
        0x748f82eeU, 0x78a5636fU, 0x84c87814U, 0x8cc70208U,
        0x90befffaU, 0xa4506cebU, 0xbef9a3f7U, 0xc67178f2U
    };
    uint32_t h[8] = {
        0x6a09e667U, 0xbb67ae85U, 0x3c6ef372U, 0xa54ff53aU,
        0x510e527fU, 0x9b05688cU, 0x1f83d9abU, 0x5be0cd19U
    };
    uint8_t blk[64];
    uint64_t bit_len = (uint64_t)len * 8ULL;
    size_t off = 0U;
    int phase = 0;

    while (phase < 2) {
        uint32_t w[64];
        uint32_t a, b, c, d, e, f, g, hh;
        size_t i;

        if (off + 64U <= len) {
            memcpy(blk, msg + off, 64U);
            off += 64U;
        } else if (phase == 0) {
            size_t rem = len - off;
            memset(blk, 0, 64U);
            if (rem > 0U) {
                memcpy(blk, msg + off, rem);
            }
            blk[rem] = 0x80U;
            off = len;
            if (rem <= 55U) {
                for (i = 0U; i < 8U; i++) {
                    blk[56U + i] = (uint8_t)((bit_len >> (56U - 8U * i)) & 0xFFULL);
                }
                phase = 2;
            } else {
                phase = 1;
            }
        } else {
            memset(blk, 0, 64U);
            for (i = 0U; i < 8U; i++) {
                blk[56U + i] = (uint8_t)((bit_len >> (56U - 8U * i)) & 0xFFULL);
            }
            phase = 2;
        }

        for (i = 0U; i < 16U; i++) {
            w[i] = ((uint32_t)blk[4U * i] << 24U) |
                   ((uint32_t)blk[4U * i + 1U] << 16U) |
                   ((uint32_t)blk[4U * i + 2U] << 8U) |
                   ((uint32_t)blk[4U * i + 3U]);
        }
        for (i = 16U; i < 64U; i++) {
            uint32_t s0 = rotr32(w[i - 15U], 7U) ^ rotr32(w[i - 15U], 18U) ^ (w[i - 15U] >> 3U);
            uint32_t s1 = rotr32(w[i - 2U], 17U) ^ rotr32(w[i - 2U], 19U) ^ (w[i - 2U] >> 10U);
            w[i] = w[i - 16U] + s0 + w[i - 7U] + s1;
        }

        a = h[0];
        b = h[1];
        c = h[2];
        d = h[3];
        e = h[4];
        f = h[5];
        g = h[6];
        hh = h[7];

        for (i = 0U; i < 64U; i++) {
            uint32_t S1 = rotr32(e, 6U) ^ rotr32(e, 11U) ^ rotr32(e, 25U);
            uint32_t ch = (e & f) ^ ((~e) & g);
            uint32_t temp1 = hh + S1 + ch + k256[i] + w[i];
            uint32_t S0 = rotr32(a, 2U) ^ rotr32(a, 13U) ^ rotr32(a, 22U);
            uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
            uint32_t temp2 = S0 + maj;

            hh = g;
            g = f;
            f = e;
            e = d + temp1;
            d = c;
            c = b;
            b = a;
            a = temp1 + temp2;
        }

        h[0] += a;
        h[1] += b;
        h[2] += c;
        h[3] += d;
        h[4] += e;
        h[5] += f;
        h[6] += g;
        h[7] += hh;
    }

    {
        size_t i;
        for (i = 0U; i < 8U; i++) {
            out[4U * i] = (uint8_t)((h[i] >> 24U) & 0xFFU);
            out[4U * i + 1U] = (uint8_t)((h[i] >> 16U) & 0xFFU);
            out[4U * i + 2U] = (uint8_t)((h[i] >> 8U) & 0xFFU);
            out[4U * i + 3U] = (uint8_t)(h[i] & 0xFFU);
        }
    }
}

/* =========================================================================
 * Canonical KEM KATs & Voronoi Boundary Tie KATs (Bit-Exact with Go Oracle)
 * ========================================================================= */

typedef struct {
    int level;
    int index;
    size_t pk_bytes;
    size_t ct_bytes;
    size_t u_bytes;
    unsigned int du;
    const char *sk_seed_hex;
    const char *coins_hex;
    const char *pk_sha256_hex;
    const char *ct_sha256_hex;
    const char *ss_hex;
    const char *rej_u0_hex;
    const char *rej_utrail_hex;
    const char *rej_vtail_hex;
} kem_kat_vec_t;

static const kem_kat_vec_t k_kem_kats[6] = {
    {
        1, 0, SELENE1_PUBLIC_KEY_SIZE, SELENE1_CIPHERTEXT_SIZE, SELENE1_U_BYTES, SELENE1_DU,
        "05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
        "102132435465768798a9bacbdcedfe0f2031425364758697a8b9cadbecfd0e1f30",
        "fd26383a508bae7108bb0506c61b01ef9135982b72eedc5e9d748206d94c7119",
        "abea9e0982239847763b31ffaa72a80872575b126b2da27f11590c64aa022941",
        "241685d23ec61ba022fc05d48f9e0c3c58312faa35250c1ccc85e28d5911f100",
        "54f2593cb362f08a2cf911beea346dc892c063b19f644df5f4baa699cc9d0c53",
        "3930ef39e876797ff8fd9e29ea10218de4d6b7673ff12c1d48d4e5a2f8260c0c",
        "cb45dd0483785a415c558ce20816c5b69db1027656bf54d747f492e3a3b460a1"
    },
    {
        1, 1, SELENE1_PUBLIC_KEY_SIZE, SELENE1_CIPHERTEXT_SIZE, SELENE1_U_BYTES, SELENE1_DU,
        "2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
        "45566778899aabbccddeef00112233445566778899aabbccddeeff102132435465",
        "72d43d118134acd637456ff2a8a9ea362922cd1d5fad3db2d09665bdd3335a5b",
        "671db42b5af78d60febc53a291b5d5bc3d20a73dec28059fcd0d003a3b62550a",
        "4df6d506d16a0a367a8157ea9daa7ee054d2fc836d78a8c29cc22934637bad6e",
        "929e3b069e6f94cee08b3f534402779fcddcfb6a5c2d1c48f0a0d1af2c9b6ce7",
        "dd9f8325a71eb817619aa738a0c0a2b5cccfb601e31040658c2cfac52a824613",
        "df7368ec89e678f96e5f43d9fabfebedf6938609f567aa7a452603f1ecf7e617"
    },
    {
        3, 0, SELENE3_PUBLIC_KEY_SIZE, SELENE3_CIPHERTEXT_SIZE, SELENE3_U_BYTES, SELENE3_DU,
        "05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
        "18293a4b5c6d7e8fa0b1c2d3e4f5061728394a5b6c7d8e9fb0c1d2e3f405162738",
        "63bd1f090263051ba167b4de4246a0fa12ca88b0a91fd01d7c95c8726d5200e3",
        "eb347da7be98abd16432aba77f94d8fd641644b5a23a4efa030b6d3bd1a72f3f",
        "4a948f81a995c4f3819354560344b51bfb443082958f458af9292c7a32efb15f",
        "53b85af3408b6ecad34431bda99ba9e75cc58c5fac7107c81ccb2a1aba5134aa",
        "dba8d242625c7c523b7889e0c38055ddde6a48c925d1addbdaad328cf883a495",
        "d52a8667d4e99ddf0067474417927d074ebca4823af6d95a3f6bb0232ccd25bd"
    },
    {
        3, 1, SELENE3_PUBLIC_KEY_SIZE, SELENE3_CIPHERTEXT_SIZE, SELENE3_U_BYTES, SELENE3_DU,
        "2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
        "4d5e6f8091a2b3c4d5e6f708192a3b4c5d6e7f90a1b2c3d4e5f60718293a4b5c6d",
        "3a32a6cf44d1cd5e4c05cc12cb0d5a6bfe2885d83d05ea3d9effec559557ac5e",
        "db0696477e21242dc6cd6a87c5f9421e4fa5f79b3953e5cb652dc72314ddf454",
        "68de2464279750577ccddac9d1fbed09bee5d542b4bda5dd2a3f745f6d607d8e",
        "53576f22e0fcdb6df878c65a988bfd9e6d16c62c2cb5854b4089519c948544d5",
        "a476d43da579f8841277a3a7fdbae492aa93163ea3c7ba0df34d19b2d87513ee",
        "35e1686583018f8bb6d29be19c76e787b3fd3551310c66066dd43cf07d1b319e"
    },
    {
        5, 0, SELENE5_PUBLIC_KEY_SIZE, SELENE5_CIPHERTEXT_SIZE, SELENE5_U_BYTES, SELENE5_DU,
        "05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
        "2031425364758697a8b9cadbecfd0e1f30415263748596a7b8c9daebfc0d1e2f40",
        "6ed175d102b15d3a77b188eb31539d6cc18e4deae574f5fc169527c2aaf30c25",
        "0c181051a2dddbd113d7398ad2bde684120d19e3209722ae83a0a27d2861e6d6",
        "a3b349693292b36e4e0e3b46b60f78d9e601ebc91a443a1b0c224d836a2a9a83",
        "07facb7a9d5baee9c286a41d9f8c8f032490945176f2d5c2f222ba7e8d139703",
        "baf2f303be98384d55fea1bcd2935d1cfc81e50f263e8d2d2059cad3f8008bbe",
        "36f48d7bf343f5b4dd033ef8ae5cdd89e32fa1d8458d5eb1ca76c25ca6dfc6f0"
    },
    {
        5, 1, SELENE5_PUBLIC_KEY_SIZE, SELENE5_CIPHERTEXT_SIZE, SELENE5_U_BYTES, SELENE5_DU,
        "2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
        "5566778899aabbccddeeff102132435465768798a9bacbdcedfe0f203142536475",
        "ccfd52005e6247f3cd8369808de2a83af6e377dda3e709a8385c3eea1b5a4cfa",
        "fa99fea8525614b55d76564bc56e559180d8e99c38e104a529f1e1f5ecd956ec",
        "de1a436d45ba9544141aeb79a41d9ca43302e6ae0d7a5929a0180f14e82f309a",
        "4e72d67f9777d60a542134fed6877b10e7f47a27a833ee09d2c831e066739e7f",
        "6809813cd13f994ad473cc657549f9739249a40c101039ff7ffa87c69a9b6b27",
        "fbcdb74719a79205a95a98b23610ebcad02ca6abbf60e3eed83ba8d26bdcd813"
    }
};

typedef struct {
    const char *name;
    uint16_t w[24];
    uint32_t want_msg;
} voronoi_tie_kat_t;

static const voronoi_tie_kat_t k_voronoi_kats[5] = {
    {
        "w_tie_24way",
        {864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U,
         864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U, 864U, 0U},
        0x8852DBU
    },
    {
        "w_tie_3way",
        {864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U,
         864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U, 864U},
        0x001000U
    },
    {
        "w_tie_antipodal_facet",
        {864U, 0U, 864U, 0U, 864U, 0U, 865U, 0U, 0U, 0U, 0U, 0U,
         0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U},
        0x000000U
    },
    {
        "w_tie_cross_parity",
        {1296U, 864U, 2161U, 1729U, 432U, 0U, 432U, 0U, 432U, 0U, 432U, 0U,
         432U, 0U, 432U, 0U, 432U, 0U, 432U, 0U, 432U, 0U, 432U, 0U},
        0x7E002AU
    },
    {
        "w_tie_crosscol_zflip",
        {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 1929U, 200U,
         0U, 0U, 1929U, 200U, 0U, 0U, 1729U, 0U, 0U, 0U, 3456U, 1729U},
        0x490000U
    }
};

/* =========================================================================
 * Helper: Set 12-bit Coefficient Slot in Serialized Public Key
 * ========================================================================= */

static void set_pk12_slot(uint8_t *pk, size_t coeff_idx, uint16_t val) {
    size_t pair = coeff_idx >> 1U;
    size_t off = 3U * pair;
    uint32_t v = (uint32_t)val & 0xFFFU;
    if ((coeff_idx & 1U) == 0U) {
        pk[off] = (uint8_t)(v & 0xFFU);
        pk[off + 1U] = (uint8_t)((pk[off + 1U] & 0xF0U) | ((v >> 8U) & 0x0FU));
    } else {
        pk[off + 1U] = (uint8_t)((pk[off + 1U] & 0x0FU) | ((v & 0x0FU) << 4U));
        pk[off + 2U] = (uint8_t)((v >> 4U) & 0xFFU);
    }
}

static uint64_t xorshift64_next(uint64_t *st) {
    uint64_t x = *st;
    x ^= x << 13U;
    x ^= x >> 7U;
    x ^= x << 17U;
    *st = x;
    return x;
}

/* =========================================================================
 * 1. Voronoi Tie KATs, Packing Sphere, 0-DIV Arithmetic & NTT Schoolbook Parity
 * ========================================================================= */

static void poly_mul_schoolbook_ref(int16_t dst[288], const int16_t a[288], const int16_t b[288]) {
    int32_t prod[2U * SELENE_N - 1U];
    size_t i, j;
    int deg;

    memset(prod, 0, sizeof(prod));
    for (i = 0U; i < SELENE_N; i++) {
        int32_t ai = (int32_t)a[i];
        for (j = 0U; j < SELENE_N; j++) {
            prod[i + j] = (prod[i + j] + ai * (int32_t)b[j]) % SELENE_Q;
        }
    }
    for (deg = (int)(2U * SELENE_N - 2U); deg >= (int)SELENE_N; deg--) {
        int32_t c = prod[deg] % SELENE_Q;
        if (c != 0) {
            prod[deg - (int)SELENE_HALF_N] = (prod[deg - (int)SELENE_HALF_N] + c) % SELENE_Q;
            prod[deg - (int)SELENE_N] = (prod[deg - (int)SELENE_N] - c) % SELENE_Q;
            prod[deg] = 0;
        }
    }
    for (i = 0U; i < SELENE_N; i++) {
        int32_t v = prod[i] % SELENE_Q;
        if (v < 0) {
            v += SELENE_Q;
        }
        dst[i] = (int16_t)v;
    }
}

static void test_voronoi_ntt_and_zero_div(void) {
    size_t i, trial;
    uint64_t rng = 0x2026123086403457ULL;

    /* 1. All 5 Voronoi boundary tie KATs */
    for (i = 0U; i < 5U; i++) {
        uint32_t got = selene_leech_decode_block(k_voronoi_kats[i].w);
        check_true(k_voronoi_kats[i].name, got == k_voronoi_kats[i].want_msg);
    }

    /* 2. 256-trial deterministic packing-sphere test (||e||_2 < 1728.5) */
    for (trial = 0U; trial < 256U; trial++) {
        uint32_t msg24 = (uint32_t)(xorshift64_next(&rng) & 0xFFFFFFULL);
        uint16_t cw[24];
        uint16_t noisy[24];
        int64_t norm2 = 0;

        selene_leech_encode_block(cw, msg24);
        if (selene_leech_decode_block(cw) != msg24) {
            check_true("Leech exact noiseless roundtrip", 0);
            break;
        }
        for (i = 0U; i < 24U; i++) {
            int32_t e = (int32_t)(xorshift64_next(&rng) % 681ULL) - 340;
            int32_t v = ((int32_t)cw[i] + e) % SELENE_Q;
            if (v < 0) {
                v += SELENE_Q;
            }
            norm2 += (int64_t)e * (int64_t)e;
            noisy[i] = (uint16_t)v;
        }
        check_true("packing sphere norm2 < 1725^2", norm2 < 1725LL * 1725LL);
        if (selene_leech_decode_block(noisy) != msg24) {
            check_true("Leech packing-sphere unique decode", 0);
            break;
        }
    }

    /* 2b. Unreduced uint16 [0..65535] canonicalization modulo Q = 3457 */
    {
        uint16_t cw_ref[24];
        uint16_t w_unred[5][24];
        uint16_t w_red[24];
        size_t v_idx;

        selene_leech_encode_block(cw_ref, 0x9D6B37U);
        for (i = 0U; i < 24U; i++) {
            w_unred[0][i] = (uint16_t)(65535U - 7U * i);
            w_unred[1][i] = (uint16_t)SELENE_Q;
            w_unred[2][i] = (uint16_t)(2U * (unsigned int)SELENE_Q);
            w_unred[3][i] = (uint16_t)(40000U + 13U * i);
            w_unred[4][i] = (uint16_t)(cw_ref[i] + (uint16_t)(((i % 17U) + 1U) * (unsigned int)SELENE_Q));
        }
        check_true("LeechDecodeBlock(3457..3457) == 0", selene_leech_decode_block(w_unred[1]) == 0U);
        check_true("LeechDecodeBlock(6914..6914) == 0", selene_leech_decode_block(w_unred[2]) == 0U);
        check_true("LeechDecodeBlock(cw + k*Q) == 0x9D6B37", selene_leech_decode_block(w_unred[4]) == 0x9D6B37U);
        for (v_idx = 0U; v_idx < 5U; v_idx++) {
            for (i = 0U; i < 24U; i++) {
                w_red[i] = (uint16_t)(w_unred[v_idx][i] % (uint16_t)SELENE_Q);
            }
            if (selene_leech_decode_block(w_unred[v_idx]) != selene_leech_decode_block(w_red)) {
                check_true("LeechDecodeBlock unreduced uint16 == reduced mod Q", 0);
                break;
            }
        }
    }

    /* 3. Exhaustive 0-DIV SplitRank Compress_d, Decode12ModQ & CVP reciprocal checks */
    {
        static const unsigned int ds[4] = {3U, 5U, 6U, 10U};
        size_t d_idx;
        int32_t x, num;

        for (d_idx = 0U; d_idx < 4U; d_idx++) {
            unsigned int d = ds[d_idx];
            uint16_t mask_d = (uint16_t)((1U << d) - 1U);
            for (x = 0; x < SELENE_Q; x++) {
                uint64_t num_u = ((uint64_t)(uint16_t)x << d) + ((uint64_t)SELENE_Q >> 1U);
                uint64_t q_est = (num_u * SELENE_SPLITRANK_MULT36) >> SELENE_SPLITRANK_SHIFT36;
                uint64_t prod = q_est * (uint64_t)SELENE_Q;
                uint64_t borrow = (num_u - prod) >> 63U;
                uint16_t got;
                uint16_t want = (uint16_t)((((uint32_t)x << d) + (uint32_t)(SELENE_Q / 2)) / (uint32_t)SELENE_Q) & mask_d;
                q_est -= borrow;
                got = (uint16_t)(q_est & (uint64_t)mask_d);
                if (got != want) {
                    check_true("SplitRank Compress_d exact parity", 0);
                    return;
                }
            }
        }

        for (x = 0; x < 4096; x++) {
            int32_t diff = x - SELENE_Q;
            uint32_t m = selene_sra31_u32(diff);
            int16_t got = (int16_t)(x - (int32_t)((uint32_t)SELENE_Q & ~m));
            int16_t want = (int16_t)(x % SELENE_Q);
            if (got != want) {
                check_true("Decode12ModQ exact parity", 0);
                return;
            }
        }

        for (num = -12 * SELENE_Q; num <= 12 * SELENE_Q; num++) {
            int32_t prod = (int32_t)((uint32_t)(num + SELENE_TWO_Q) * 38825U + 3564U);
            int32_t got = selene_asr32(prod, 29U);
            int32_t shifted = num + SELENE_TWO_Q;
            int32_t want = (shifted >= 0) ? (shifted / SELENE_FOUR_Q)
                                          : -((-shifted + SELENE_FOUR_Q - 1) / SELENE_FOUR_Q);
            if (got != want) {
                check_true("Leech CVP 0-DIV reciprocal exact parity", 0);
                return;
            }
        }
    }

    /* 4. 288-point NTT / InvNTT + poly_mul_acc + poly_add vs schoolbook multiplication */
    rng = 0x9E3779B97F4A7C15ULL;
    for (trial = 0U; trial < 32U; trial++) {
        int16_t a[288], b[288], c[288];
        int16_t a_hat[288], b_hat[288], acc_hat[288];
        int16_t got[288], want[288], roundtrip[288];
        uint8_t pk_buf[432];
        int16_t unpacked[288];

        for (i = 0U; i < SELENE_N; i++) {
            a[i] = (int16_t)(xorshift64_next(&rng) % (uint64_t)SELENE_Q);
            b[i] = (int16_t)(xorshift64_next(&rng) % (uint64_t)SELENE_Q);
            c[i] = (int16_t)(xorshift64_next(&rng) % (uint64_t)SELENE_Q);
        }

        selene_dispatch_ntt288(a_hat, a);
        selene_dispatch_intt288(roundtrip, a_hat);
        if (memcmp(roundtrip, a, sizeof(a)) != 0) {
            check_true("NTT/InvNTT roundtrip", 0);
            return;
        }

        selene_dispatch_ntt288(b_hat, b);
        memset(acc_hat, 0, sizeof(acc_hat));
        selene_dispatch_poly_mul_acc(acc_hat, a_hat, b_hat);
        selene_dispatch_intt288(got, acc_hat);
        poly_mul_schoolbook_ref(want, a, b);
        if (memcmp(got, want, sizeof(got)) != 0) {
            check_true("NTT poly_mul_acc vs schoolbook", 0);
            return;
        }

        selene_dispatch_poly_add(got, c);
        for (i = 0U; i < SELENE_N; i++) {
            int16_t sum_want = (int16_t)(((int32_t)want[i] + (int32_t)c[i]) % SELENE_Q);
            if (got[i] != sum_want) {
                check_true("poly_add parity", 0);
                return;
            }
        }

        selene_dispatch_pack_poly12(pk_buf, a);
        if (selene_dispatch_unpack_poly12_strict(unpacked, pk_buf) != 0U ||
            memcmp(unpacked, a, sizeof(a)) != 0) {
            check_true("pack_poly12 / unpack_poly12_strict roundtrip", 0);
            return;
        }
    }
}

/* =========================================================================
 * 2. Canonical KEM KATs Across Public API, Expanded API, PQClean & SUPERCOP
 * ========================================================================= */

static void test_kem_kats_and_packages(void) {
    static uint8_t pk[SELENE5_PUBLIC_KEY_SIZE];
    static uint8_t pk2[SELENE5_PUBLIC_KEY_SIZE];
    static uint8_t ct[SELENE5_CIPHERTEXT_SIZE];
    static uint8_t ct2[SELENE5_CIPHERTEXT_SIZE];
    static uint8_t ct_mut[SELENE5_CIPHERTEXT_SIZE];
    static selene1_pk_t epk1;
    static selene1_sk_t esk1;
    static selene3_pk_t epk3;
    static selene3_sk_t esk3;
    static selene5_pk_t epk5;
    static selene5_sk_t esk5;

    uint8_t sk_seed[64], dk_out[64], dk_out2[64];
    uint8_t coins[33];
    uint8_t ss_want[32], rej_u0_want[32], rej_utrail_want[32], rej_vtail_want[32];
    uint8_t pk_sha_want[32], ct_sha_want[32], digest[32];
    uint8_t ss_enc[32], ss_dec[32], ss_seed[32], ss_pkg[32];
    size_t idx;

    for (idx = 0U; idx < 6U; idx++) {
        const kem_kat_vec_t *v = &k_kem_kats[idx];
        decode_hex(sk_seed, v->sk_seed_hex, 64U);
        decode_hex(coins, v->coins_hex, 33U);
        decode_hex(pk_sha_want, v->pk_sha256_hex, 32U);
        decode_hex(ct_sha_want, v->ct_sha256_hex, 32U);
        decode_hex(ss_want, v->ss_hex, 32U);
        decode_hex(rej_u0_want, v->rej_u0_hex, 32U);
        decode_hex(rej_utrail_want, v->rej_utrail_hex, 32U);
        decode_hex(rej_vtail_want, v->rej_vtail_hex, 32U);

        if (v->level == 1) {
            check_true("selene1_keygen_derand", selene1_keygen_derand(pk, dk_out, sk_seed) == 0);
            check_true("selene1 dk_out == sk_seed", memcmp(dk_out, sk_seed, 64U) == 0);
            sha256_sum(digest, pk, v->pk_bytes);
            check_true("selene1 pk SHA-256", memcmp(digest, pk_sha_want, 32U) == 0);

            check_true("selene1_encaps_derand", selene1_encaps_derand(ct, ss_enc, pk, coins) == 0);
            sha256_sum(digest, ct, v->ct_bytes);
            check_true("selene1 ct SHA-256", memcmp(digest, ct_sha_want, 32U) == 0);
            check_true("selene1 ss_enc == KAT", memcmp(ss_enc, ss_want, 32U) == 0);

            check_true("selene1_pk_parse", selene1_pk_parse(&epk1, pk) == 0);
            check_true("selene1_encaps_pk_derand", selene1_encaps_pk_derand(ct2, ss_dec, &epk1, coins) == 0);
            check_true("selene1 encaps_pk parity",
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_dec, ss_want, 32U) == 0);

            check_true("selene1_sk_expand", selene1_sk_expand(&esk1, sk_seed) == 0);
            check_true("selene1 esk.pub.pk_bytes", memcmp(esk1.pub.pk_bytes, pk, v->pk_bytes) == 0);
            check_true("selene1_decaps", selene1_decaps(ss_dec, ct, &esk1) == 0);
            check_true("selene1 ss_dec == KAT", memcmp(ss_dec, ss_want, 32U) == 0);
            check_true("selene1_decaps_seed", selene1_decaps_seed(ss_seed, ct, sk_seed) == 0);
            check_true("selene1 ss_seed == KAT", memcmp(ss_seed, ss_want, 32U) == 0);

            /* Implicit rejection probes */
            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[0] ^= 0x01U;
            check_true("selene1 rejU0",
                       selene1_decaps(ss_dec, ct_mut, &esk1) == 0 && memcmp(ss_dec, rej_u0_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[v->u_bytes - 1U] ^= 0x80U;
            check_true("selene1 rejUTrail",
                       selene1_decaps(ss_dec, ct_mut, &esk1) == 0 && memcmp(ss_dec, rej_utrail_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[v->ct_bytes - 1U] ^= 0x01U;
            check_true("selene1 rejVTail",
                       selene1_decaps(ss_dec, ct_mut, &esk1) == 0 && memcmp(ss_dec, rej_vtail_want, 32U) == 0);
            selene1_sk_zeroize(&esk1);

            /* PQClean & SUPERCOP bit-exact KAT parity */
            check_true("PQClean SELENE-1 keypair_derand",
                       PQCLEAN_SELENE1_CLEAN_crypto_kem_keypair_derand(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0 && memcmp(dk_out2, sk_seed, 64U) == 0);
            check_true("PQClean SELENE-1 enc_derand",
                       PQCLEAN_SELENE1_CLEAN_crypto_kem_enc_derand(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0);
            check_true("PQClean SELENE-1 dec + rejVTail",
                       PQCLEAN_SELENE1_CLEAN_crypto_kem_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       PQCLEAN_SELENE1_CLEAN_crypto_kem_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);

            check_true("SUPERCOP SELENE-1 keypair_derand",
                       sc_selene1_keygen_derand_impl(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0);
            check_true("SUPERCOP SELENE-1 enc_derand + dec + rejVTail",
                       sc_selene1_encaps_derand_impl(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene1_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene1_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);
        } else if (v->level == 3) {
            check_true("selene3_keygen_derand", selene3_keygen_derand(pk, dk_out, sk_seed) == 0);
            sha256_sum(digest, pk, v->pk_bytes);
            check_true("selene3 pk SHA-256", memcmp(digest, pk_sha_want, 32U) == 0);

            check_true("selene3_encaps_derand", selene3_encaps_derand(ct, ss_enc, pk, coins) == 0);
            sha256_sum(digest, ct, v->ct_bytes);
            check_true("selene3 ct SHA-256", memcmp(digest, ct_sha_want, 32U) == 0);
            check_true("selene3 ss_enc == KAT", memcmp(ss_enc, ss_want, 32U) == 0);

            check_true("selene3_pk_parse", selene3_pk_parse(&epk3, pk) == 0);
            check_true("selene3_encaps_pk_derand", selene3_encaps_pk_derand(ct2, ss_dec, &epk3, coins) == 0);
            check_true("selene3 encaps_pk parity",
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_dec, ss_want, 32U) == 0);

            check_true("selene3_sk_expand", selene3_sk_expand(&esk3, sk_seed) == 0);
            check_true("selene3_decaps", selene3_decaps(ss_dec, ct, &esk3) == 0);
            check_true("selene3 ss_dec == KAT", memcmp(ss_dec, ss_want, 32U) == 0);
            check_true("selene3_decaps_seed", selene3_decaps_seed(ss_seed, ct, sk_seed) == 0);
            check_true("selene3 ss_seed == KAT", memcmp(ss_seed, ss_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[0] ^= 0x01U;
            check_true("selene3 rejU0",
                       selene3_decaps(ss_dec, ct_mut, &esk3) == 0 && memcmp(ss_dec, rej_u0_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[v->u_bytes - 1U] ^= 0x80U;
            check_true("selene3 rejUTrail",
                       selene3_decaps(ss_dec, ct_mut, &esk3) == 0 && memcmp(ss_dec, rej_utrail_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[v->ct_bytes - 1U] ^= 0x01U;
            check_true("selene3 rejVTail",
                       selene3_decaps(ss_dec, ct_mut, &esk3) == 0 && memcmp(ss_dec, rej_vtail_want, 32U) == 0);
            selene3_sk_zeroize(&esk3);

            check_true("PQClean SELENE-3 KAT parity",
                       PQCLEAN_SELENE3_CLEAN_crypto_kem_keypair_derand(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0 &&
                       PQCLEAN_SELENE3_CLEAN_crypto_kem_enc_derand(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       PQCLEAN_SELENE3_CLEAN_crypto_kem_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       PQCLEAN_SELENE3_CLEAN_crypto_kem_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);

            check_true("SUPERCOP SELENE-3 KAT parity",
                       sc_selene3_keygen_derand_impl(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0 &&
                       sc_selene3_encaps_derand_impl(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene3_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene3_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);
        } else {
            check_true("selene5_keygen_derand", selene5_keygen_derand(pk, dk_out, sk_seed) == 0);
            sha256_sum(digest, pk, v->pk_bytes);
            check_true("selene5 pk SHA-256", memcmp(digest, pk_sha_want, 32U) == 0);

            check_true("selene5_encaps_derand", selene5_encaps_derand(ct, ss_enc, pk, coins) == 0);
            sha256_sum(digest, ct, v->ct_bytes);
            check_true("selene5 ct SHA-256", memcmp(digest, ct_sha_want, 32U) == 0);
            check_true("selene5 ss_enc == KAT", memcmp(ss_enc, ss_want, 32U) == 0);

            check_true("selene5_pk_parse", selene5_pk_parse(&epk5, pk) == 0);
            check_true("selene5_encaps_pk_derand", selene5_encaps_pk_derand(ct2, ss_dec, &epk5, coins) == 0);
            check_true("selene5 encaps_pk parity",
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_dec, ss_want, 32U) == 0);

            check_true("selene5_sk_expand", selene5_sk_expand(&esk5, sk_seed) == 0);
            check_true("selene5_decaps", selene5_decaps(ss_dec, ct, &esk5) == 0);
            check_true("selene5 ss_dec == KAT", memcmp(ss_dec, ss_want, 32U) == 0);
            check_true("selene5_decaps_seed", selene5_decaps_seed(ss_seed, ct, sk_seed) == 0);
            check_true("selene5 ss_seed == KAT", memcmp(ss_seed, ss_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[0] ^= 0x01U;
            check_true("selene5 rejU0",
                       selene5_decaps(ss_dec, ct_mut, &esk5) == 0 && memcmp(ss_dec, rej_u0_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[0] = 0x81U;
            ct_mut[1] = (uint8_t)((ct_mut[1] & 0xF0U) | 0x0DU);
            check_true("selene5 rejUTrail (non-canonical u[0]=3457)",
                       selene5_decaps(ss_dec, ct_mut, &esk5) == 0 && memcmp(ss_dec, rej_utrail_want, 32U) == 0);

            memcpy(ct_mut, ct, v->ct_bytes);
            ct_mut[v->ct_bytes - 1U] ^= 0x01U;
            check_true("selene5 rejVTail",
                       selene5_decaps(ss_dec, ct_mut, &esk5) == 0 && memcmp(ss_dec, rej_vtail_want, 32U) == 0);
            selene5_sk_zeroize(&esk5);

            check_true("PQClean SELENE-5 KAT parity",
                       PQCLEAN_SELENE5_CLEAN_crypto_kem_keypair_derand(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0 &&
                       PQCLEAN_SELENE5_CLEAN_crypto_kem_enc_derand(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       PQCLEAN_SELENE5_CLEAN_crypto_kem_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       PQCLEAN_SELENE5_CLEAN_crypto_kem_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);

            check_true("SUPERCOP SELENE-5 KAT parity",
                       sc_selene5_keygen_derand_impl(pk2, dk_out2, sk_seed) == 0 &&
                       memcmp(pk2, pk, v->pk_bytes) == 0 &&
                       sc_selene5_encaps_derand_impl(ct2, ss_pkg, pk2, coins) == 0 &&
                       memcmp(ct2, ct, v->ct_bytes) == 0 && memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene5_dec(ss_pkg, ct2, dk_out2) == 0 &&
                       memcmp(ss_pkg, ss_want, 32U) == 0 &&
                       supercop_selene5_dec(ss_pkg, ct_mut, dk_out2) == 0 &&
                       memcmp(ss_pkg, rej_vtail_want, 32U) == 0);
        }
    }

    /* Randomized roundtrips across C API, PQClean, and SUPERCOP */
    check_true("selene1 randomized roundtrip",
               selene1_keygen(pk, dk_out) == 0 &&
               selene1_encaps(ct, ss_enc, pk) == 0 &&
               selene1_decaps_seed(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0 &&
               selene1_pk_parse(&epk1, pk) == 0 &&
               selene1_encaps_pk(ct2, ss_enc, &epk1) == 0 &&
               selene1_decaps_seed(ss_dec, ct2, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);

    check_true("selene3 randomized roundtrip",
               selene3_keygen(pk, dk_out) == 0 &&
               selene3_encaps(ct, ss_enc, pk) == 0 &&
               selene3_decaps_seed(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);

    check_true("selene5 randomized roundtrip",
               selene5_keygen(pk, dk_out) == 0 &&
               selene5_encaps(ct, ss_enc, pk) == 0 &&
               selene5_decaps_seed(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);

    check_true("PQClean randomized roundtrips",
               PQCLEAN_SELENE1_CLEAN_crypto_kem_keypair(pk, dk_out) == 0 &&
               PQCLEAN_SELENE1_CLEAN_crypto_kem_enc(ct, ss_enc, pk) == 0 &&
               PQCLEAN_SELENE1_CLEAN_crypto_kem_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0 &&
               PQCLEAN_SELENE3_CLEAN_crypto_kem_keypair(pk, dk_out) == 0 &&
               PQCLEAN_SELENE3_CLEAN_crypto_kem_enc(ct, ss_enc, pk) == 0 &&
               PQCLEAN_SELENE3_CLEAN_crypto_kem_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0 &&
               PQCLEAN_SELENE5_CLEAN_crypto_kem_keypair(pk, dk_out) == 0 &&
               PQCLEAN_SELENE5_CLEAN_crypto_kem_enc(ct, ss_enc, pk) == 0 &&
               PQCLEAN_SELENE5_CLEAN_crypto_kem_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);

    check_true("SUPERCOP randomized roundtrips",
               supercop_selene1_keypair(pk, dk_out) == 0 &&
               supercop_selene1_enc(ct, ss_enc, pk) == 0 &&
               supercop_selene1_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0 &&
               supercop_selene3_keypair(pk, dk_out) == 0 &&
               supercop_selene3_enc(ct, ss_enc, pk) == 0 &&
               supercop_selene3_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0 &&
               supercop_selene5_keypair(pk, dk_out) == 0 &&
               supercop_selene5_enc(ct, ss_enc, pk) == 0 &&
               supercop_selene5_dec(ss_dec, ct, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
}

/* =========================================================================
 * 3. Exhaustive Public-Key Canonicality (< 3457 at All 2,592 Slots) & Guards
 * ========================================================================= */

static int all_zero(const uint8_t *buf, size_t len) {
    size_t i;
    uint8_t acc = 0U;
    for (i = 0U; i < len; i++) {
        acc |= buf[i];
    }
    return acc == 0U;
}

static void test_pk_canonicality_and_null_guards(void) {
    static uint8_t pk1[SELENE1_PUBLIC_KEY_SIZE], pk1_mut[SELENE1_PUBLIC_KEY_SIZE];
    static uint8_t pk3[SELENE3_PUBLIC_KEY_SIZE], pk3_mut[SELENE3_PUBLIC_KEY_SIZE];
    static uint8_t pk5[SELENE5_PUBLIC_KEY_SIZE], pk5_mut[SELENE5_PUBLIC_KEY_SIZE];
    static uint8_t ct[SELENE5_CIPHERTEXT_SIZE];
    static selene1_pk_t epk1;
    static selene1_sk_t esk1;
    static selene3_pk_t epk3;
    static selene5_pk_t epk5;
    uint8_t seed[64], dk[64], coins[33], ss[32];
    size_t slot;

    decode_hex(seed, k_kem_kats[0].sk_seed_hex, 64U);
    decode_hex(coins, k_kem_kats[0].coins_hex, 33U);
    (void)selene1_keygen_derand(pk1, dk, seed);
    (void)selene3_keygen_derand(pk3, dk, seed);
    (void)selene5_keygen_derand(pk5, dk, seed);

    /* SELENE-1: all 576 12-bit slots */
    for (slot = 0U; slot < (size_t)SELENE1_K * (size_t)SELENE_N; slot++) {
        uint16_t bad_val = ((slot & 1U) == 0U) ? 3457U : 4095U;
        memcpy(pk1_mut, pk1, sizeof(pk1));
        set_pk12_slot(pk1_mut, slot, bad_val);
        if (selene1_pk_parse(&epk1, pk1_mut) != -1) {
            check_true("selene1_pk_parse rejects >= 3457", 0);
            break;
        }
        memset(ct, 0xAA, SELENE1_CIPHERTEXT_SIZE);
        memset(ss, 0xBB, 32U);
        if (selene1_encaps_derand(ct, ss, pk1_mut, coins) != -1 ||
            !all_zero(ct, SELENE1_CIPHERTEXT_SIZE) || !all_zero(ss, 32U)) {
            check_true("selene1_encaps_derand rejects >= 3457 & zeroizes ct/ss", 0);
            break;
        }
        if (slot < 4U || slot >= (size_t)SELENE1_K * (size_t)SELENE_N - 4U) {
            memset(ct, 0xCC, SELENE1_CIPHERTEXT_SIZE);
            memset(ss, 0xDD, 32U);
            check_true("selene1_encaps rejects >= 3457 & zeroizes ct/ss",
                       selene1_encaps(ct, ss, pk1_mut) == -1 &&
                       all_zero(ct, SELENE1_CIPHERTEXT_SIZE) && all_zero(ss, 32U));
            memset(ct, 0xEE, SELENE1_CIPHERTEXT_SIZE);
            memset(ss, 0xFF, 32U);
            check_true("PQClean & SUPERCOP SELENE-1 reject >= 3457 & zeroize",
                       PQCLEAN_SELENE1_CLEAN_crypto_kem_enc(ct, ss, pk1_mut) == -1 &&
                       all_zero(ct, SELENE1_CIPHERTEXT_SIZE) && all_zero(ss, 32U) &&
                       supercop_selene1_enc(ct, ss, pk1_mut) == -1);
            memcpy(pk1_mut, pk1, sizeof(pk1));
            set_pk12_slot(pk1_mut, slot, 3456U);
            check_true("selene1 accepts 3456 (Q-1)",
                       selene1_pk_parse(&epk1, pk1_mut) == 0 &&
                       selene1_encaps_derand(ct, ss, pk1_mut, coins) == 0);
        }
    }

    /* SELENE-3: all 864 12-bit slots */
    for (slot = 0U; slot < (size_t)SELENE3_K * (size_t)SELENE_N; slot++) {
        uint16_t bad_val = ((slot & 1U) == 0U) ? 3457U : 4095U;
        memcpy(pk3_mut, pk3, sizeof(pk3));
        set_pk12_slot(pk3_mut, slot, bad_val);
        if (selene3_pk_parse(&epk3, pk3_mut) != -1) {
            check_true("selene3_pk_parse rejects >= 3457", 0);
            break;
        }
        memset(ct, 0xAA, SELENE3_CIPHERTEXT_SIZE);
        memset(ss, 0xBB, 32U);
        if (selene3_encaps_derand(ct, ss, pk3_mut, coins) != -1 ||
            !all_zero(ct, SELENE3_CIPHERTEXT_SIZE) || !all_zero(ss, 32U)) {
            check_true("selene3_encaps_derand rejects >= 3457 & zeroizes ct/ss", 0);
            break;
        }
        if (slot < 2U || slot >= (size_t)SELENE3_K * (size_t)SELENE_N - 2U) {
            memset(ct, 0xCC, SELENE3_CIPHERTEXT_SIZE);
            memset(ss, 0xDD, 32U);
            check_true("selene3_encaps rejects >= 3457 & zeroizes ct/ss",
                       selene3_encaps(ct, ss, pk3_mut) == -1 &&
                       all_zero(ct, SELENE3_CIPHERTEXT_SIZE) && all_zero(ss, 32U));
        }
    }

    /* SELENE-5: all 1,152 12-bit slots */
    for (slot = 0U; slot < (size_t)SELENE5_K * (size_t)SELENE_N; slot++) {
        uint16_t bad_val = ((slot & 1U) == 0U) ? 3457U : 4095U;
        memcpy(pk5_mut, pk5, sizeof(pk5));
        set_pk12_slot(pk5_mut, slot, bad_val);
        if (selene5_pk_parse(&epk5, pk5_mut) != -1) {
            check_true("selene5_pk_parse rejects >= 3457", 0);
            break;
        }
        memset(ct, 0xAA, SELENE5_CIPHERTEXT_SIZE);
        memset(ss, 0xBB, 32U);
        if (selene5_encaps_derand(ct, ss, pk5_mut, coins) != -1 ||
            !all_zero(ct, SELENE5_CIPHERTEXT_SIZE) || !all_zero(ss, 32U)) {
            check_true("selene5_encaps_derand rejects >= 3457 & zeroizes ct/ss", 0);
            break;
        }
        if (slot < 2U || slot >= (size_t)SELENE5_K * (size_t)SELENE_N - 2U) {
            memset(ct, 0xCC, SELENE5_CIPHERTEXT_SIZE);
            memset(ss, 0xDD, 32U);
            check_true("selene5_encaps rejects >= 3457 & zeroizes ct/ss",
                       selene5_encaps(ct, ss, pk5_mut) == -1 &&
                       all_zero(ct, SELENE5_CIPHERTEXT_SIZE) && all_zero(ss, 32U));
        }
    }

    /* NULL pointer guards */
    check_true("selene_randombytes(NULL, 1) == -1", selene_randombytes(NULL, 1U) == -1);
    check_true("selene_randombytes(NULL, 0) == 0", selene_randombytes(NULL, 0U) == 0);
    selene_leech_encode_block(NULL, 0x123456U);
    check_true("selene_leech_decode_block(NULL) == 0", selene_leech_decode_block(NULL) == 0U);

    check_true("selene1 NULL guards",
               selene1_keygen_derand(NULL, dk, seed) == -1 &&
               selene1_keygen_derand(pk1, NULL, seed) == -1 &&
               selene1_keygen_derand(pk1, dk, NULL) == -1 &&
               selene1_keygen(NULL, dk) == -1 &&
               selene1_keygen(pk1, NULL) == -1 &&
               selene1_encaps_derand(NULL, ss, pk1, coins) == -1 &&
               selene1_encaps_derand(ct, NULL, pk1, coins) == -1 &&
               selene1_encaps_derand(ct, ss, NULL, coins) == -1 &&
               selene1_encaps_derand(ct, ss, pk1, NULL) == -1 &&
               selene1_encaps(NULL, ss, pk1) == -1 &&
               selene1_encaps(ct, NULL, pk1) == -1 &&
               selene1_encaps(ct, ss, NULL) == -1 &&
               selene1_pk_parse(NULL, pk1) == -1 &&
               selene1_pk_parse(&epk1, NULL) == -1 &&
               selene1_sk_expand(NULL, seed) == -1 &&
               selene1_sk_expand(&esk1, NULL) == -1 &&
               selene1_encaps_pk_derand(NULL, ss, &epk1, coins) == -1 &&
               selene1_encaps_pk(NULL, ss, &epk1) == -1 &&
               selene1_decaps(NULL, ct, &esk1) == -1 &&
               selene1_decaps(ss, NULL, &esk1) == -1 &&
               selene1_decaps(ss, ct, NULL) == -1 &&
               selene1_decaps_seed(NULL, ct, seed) == -1 &&
               selene1_decaps_seed(ss, NULL, seed) == -1 &&
               selene1_decaps_seed(ss, ct, NULL) == -1);
}

/* =========================================================================
 * 4. Four Mandatory Cryptographic Primitive Invariant Checks
 * ========================================================================= */

static void test_four_crypto_invariants(void) {
    static const char *prefixes[7] = {
        "SELENE-v1-G", "SELENE-v1-MAT", "SELENE-v1-CBD", "SELENE-v1-PK",
        "SELENE-v1-H", "SELENE-v1-KDF", "SELENE-v1-REJ"
    };
    static const uint8_t ids[3] = {1U, 3U, 5U};
    uint8_t digests[21][32];
    size_t p, id_idx, i, j;

    /* Invariant 1 & 2: Non-affinity & domain separation across all 21 (prefix, id) schedules */
    for (p = 0U; p < 7U; p++) {
        size_t plen = strlen(prefixes[p]);
        for (id_idx = 0U; id_idx < 3U; id_idx++) {
            uint8_t a[32], b[32], c[32], abc[32];
            uint8_t fa[64], fb[64], fc[64], fabc[64];
            uint8_t xor_acc = 0U;
            selene_shake256_ctx ctx;
            size_t slot = p * 3U + id_idx;

            for (i = 0U; i < 32U; i++) {
                uint32_t ai = (uint32_t)(i * 17U + p * 5U + 3U) & 0xFFU;
                uint32_t bi = (uint32_t)(i * 29U + id_idx * 11U + 7U) & 0xFFU;
                uint32_t ci = (uint32_t)(i * 43U + 0xA5U) & 0xFFU;
                a[i] = (uint8_t)ai;
                b[i] = (uint8_t)bi;
                c[i] = (uint8_t)ci;
                abc[i] = (uint8_t)(ai ^ bi ^ ci);
            }

            selene_shake256_init(&ctx);
            selene_shake256_absorb(&ctx, (const uint8_t *)prefixes[p], plen);
            selene_shake256_absorb(&ctx, &ids[id_idx], 1U);
            selene_shake256_absorb(&ctx, a, 32U);
            selene_shake256_squeeze(&ctx, fa, 64U);
            memcpy(digests[slot], fa, 32U);

            selene_shake256_init(&ctx);
            selene_shake256_absorb(&ctx, (const uint8_t *)prefixes[p], plen);
            selene_shake256_absorb(&ctx, &ids[id_idx], 1U);
            selene_shake256_absorb(&ctx, b, 32U);
            selene_shake256_squeeze(&ctx, fb, 64U);

            selene_shake256_init(&ctx);
            selene_shake256_absorb(&ctx, (const uint8_t *)prefixes[p], plen);
            selene_shake256_absorb(&ctx, &ids[id_idx], 1U);
            selene_shake256_absorb(&ctx, c, 32U);
            selene_shake256_squeeze(&ctx, fc, 64U);

            selene_shake256_init(&ctx);
            selene_shake256_absorb(&ctx, (const uint8_t *)prefixes[p], plen);
            selene_shake256_absorb(&ctx, &ids[id_idx], 1U);
            selene_shake256_absorb(&ctx, abc, 32U);
            selene_shake256_squeeze(&ctx, fabc, 64U);

            for (i = 0U; i < 64U; i++) {
                uint32_t xw = (uint32_t)fa[i] ^ (uint32_t)fb[i] ^ (uint32_t)fc[i] ^ (uint32_t)fabc[i];
                xor_acc = (uint8_t)((uint32_t)xor_acc | xw);
            }
            check_true("SHAKE256 schedule non-affinity", xor_acc != 0U);
        }
    }
    for (i = 0U; i < 21U; i++) {
        for (j = i + 1U; j < 21U; j++) {
            if (memcmp(digests[i], digests[j], 32U) == 0) {
                check_true("21 domain schedules pairwise distinct", 0);
                return;
            }
        }
    }

    /* Non-affinity of LeechDecodeBlock */
    {
        uint16_t wa[24], wb[24], wc[24], wabc[24];
        uint32_t non_affine = 0U;
        for (i = 0U; i < 24U; i++) {
            wa[i] = (uint16_t)((i * 137U + 19U) % (unsigned int)SELENE_Q);
            wb[i] = (uint16_t)((i * 251U + 863U) % (unsigned int)SELENE_Q);
            wc[i] = (uint16_t)((i * 509U + 1729U) % (unsigned int)SELENE_Q);
            wabc[i] = (uint16_t)(((uint32_t)wa[i] + (uint32_t)wb[i] + (uint32_t)wc[i]) % (uint32_t)SELENE_Q);
        }
        non_affine = selene_leech_decode_block(wa) ^
                     selene_leech_decode_block(wb) ^
                     selene_leech_decode_block(wc) ^
                     selene_leech_decode_block(wabc);
        check_true("LeechDecodeBlock non-affinity", non_affine != 0U);
    }

    /* Invariant 2b & 3: All 264 FO message bits & every d[0..31] / z[0..31] key byte active */
    {
        static uint8_t pk_base[SELENE1_PUBLIC_KEY_SIZE], pk_mut[SELENE1_PUBLIC_KEY_SIZE];
        static uint8_t ct_base[SELENE1_CIPHERTEXT_SIZE], ct_mut[SELENE1_CIPHERTEXT_SIZE];
        uint8_t seed_base[64], seed_mut[64], dk[64];
        uint8_t coins_base[33], coins_mut[33];
        uint8_t ss_base[32], ss_mut[32], rej_base[32], rej_mut[32];
        size_t bit;

        decode_hex(seed_base, k_kem_kats[0].sk_seed_hex, 64U);
        decode_hex(coins_base, k_kem_kats[0].coins_hex, 33U);
        (void)selene1_keygen_derand(pk_base, dk, seed_base);
        (void)selene1_encaps_derand(ct_base, ss_base, pk_base, coins_base);

        for (bit = 0U; bit < 264U; bit++) {
            memcpy(coins_mut, coins_base, 33U);
            coins_mut[bit >> 3U] ^= (uint8_t)(1U << (bit & 7U));
            (void)selene1_encaps_derand(ct_mut, ss_mut, pk_base, coins_mut);
            if (memcmp(ct_mut, ct_base, sizeof(ct_base)) == 0 ||
                memcmp(ss_mut, ss_base, 32U) == 0) {
                check_true("all 264 FO message bits active", 0);
                break;
            }
        }

        memcpy(ct_mut, ct_base, sizeof(ct_base));
        ct_mut[0] ^= 0x01U;
        (void)selene1_decaps_seed(rej_base, ct_mut, seed_base);

        for (i = 0U; i < 32U; i++) {
            memcpy(seed_mut, seed_base, 64U);
            seed_mut[i] ^= 0x80U;
            (void)selene1_keygen_derand(pk_mut, dk, seed_mut);
            if (memcmp(pk_mut, pk_base, sizeof(pk_base)) == 0) {
                check_true("every d[0..31] key byte active", 0);
                break;
            }

            memcpy(seed_mut, seed_base, 64U);
            seed_mut[32U + i] ^= 0x80U;
            (void)selene1_keygen_derand(pk_mut, dk, seed_mut);
            (void)selene1_decaps_seed(rej_mut, ct_mut, seed_mut);
            if (memcmp(pk_mut, pk_base, sizeof(pk_base)) != 0 ||
                memcmp(rej_mut, rej_base, 32U) == 0) {
                check_true("every z[0..31] implicit-rejection byte active & pk-independent", 0);
                break;
            }
        }
    }
}

/* =========================================================================
 * 5. Pairwise Cross-Tier Matrix & Multi-Threaded Concurrency Stress Test
 * ========================================================================= */

static void test_pairwise_tier_matrix(void) {
    const char *tiers[8];
    size_t n_tiers = selene_available_tiers(tiers, 8U);
    static uint8_t pk_ref[SELENE5_PUBLIC_KEY_SIZE], pk_cur[SELENE5_PUBLIC_KEY_SIZE];
    static uint8_t ct_ref[SELENE5_CIPHERTEXT_SIZE], ct_cur[SELENE5_CIPHERTEXT_SIZE];
    uint8_t seed[64], dk[64], coins[33], ss_ref[32], ss_cur[32];
    size_t t;

    if (n_tiers <= 1U) {
        return;
    }

    decode_hex(seed, k_kem_kats[4].sk_seed_hex, 64U);
    decode_hex(coins, k_kem_kats[4].coins_hex, 33U);

    (void)selene_set_tier(tiers[0]);
    (void)selene5_keygen_derand(pk_ref, dk, seed);
    (void)selene5_encaps_derand(ct_ref, ss_ref, pk_ref, coins);

    for (t = 1U; t < n_tiers; t++) {
        uint16_t w_hi[24];
        size_t k;
        uint32_t m_ref, m_cur;
        for (k = 0U; k < 24U; k++) {
            w_hi[k] = (uint16_t)(65535U - 7U * k);
        }
        (void)selene_set_tier(tiers[0]);
        m_ref = selene_leech_decode_block(w_hi);
        (void)selene_set_tier(tiers[t]);
        m_cur = selene_leech_decode_block(w_hi);
        check_true("cross-tier unreduced uint16 LeechDecodeBlock bit-exact", m_cur == m_ref);

        (void)selene5_keygen_derand(pk_cur, dk, seed);
        (void)selene5_encaps_derand(ct_cur, ss_cur, pk_cur, coins);
        check_true("cross-tier SELENE-5 pk/ct/ss bit-exact",
                   memcmp(pk_cur, pk_ref, sizeof(pk_ref)) == 0 &&
                   memcmp(ct_cur, ct_ref, sizeof(ct_ref)) == 0 &&
                   memcmp(ss_cur, ss_ref, 32U) == 0);
        (void)selene5_decaps_seed(ss_cur, ct_ref, seed);
        check_true("cross-tier SELENE-5 decaps_seed bit-exact",
                   memcmp(ss_cur, ss_ref, 32U) == 0);
    }
    (void)selene_set_tier_code(SELENE_TIER_AUTO);
}

#if SELENE_HAS_PTHREAD_TEST
typedef struct {
    selene3_pk_t pk;
    selene3_sk_t sk;
    int failed;
} thread_shared_t;

static void *concurrency_worker(void *arg) {
    thread_shared_t *sh = (thread_shared_t *)arg;
    uint8_t coins[33];
    uint8_t ct[SELENE3_CIPHERTEXT_SIZE];
    uint8_t ct_bad[SELENE3_CIPHERTEXT_SIZE];
    uint8_t ss_enc[32], ss_dec[32], ss_rej[32];
    size_t iter, i;

    for (iter = 0U; iter < 24U; iter++) {
        for (i = 0U; i < 33U; i++) {
            coins[i] = (uint8_t)((iter * 37U + i * 13U) ^ (uintptr_t)&coins[0]);
        }
        if (selene3_encaps_pk_derand(ct, ss_enc, &sh->pk, coins) != 0 ||
            selene3_decaps(ss_dec, ct, &sh->sk) != 0 ||
            memcmp(ss_enc, ss_dec, 32U) != 0) {
            sh->failed = 1;
            return NULL;
        }
        memcpy(ct_bad, ct, sizeof(ct));
        ct_bad[iter % sizeof(ct)] ^= 0x01U;
        if (selene3_decaps(ss_rej, ct_bad, &sh->sk) != 0 ||
            memcmp(ss_rej, ss_enc, 32U) == 0) {
            sh->failed = 1;
            return NULL;
        }
    }
    return NULL;
}

static void test_multithreaded_concurrency(void) {
    static thread_shared_t shared;
    pthread_t threads[4];
    uint8_t seed[64], pk_bytes[SELENE3_PUBLIC_KEY_SIZE], dk[64];
    size_t i;

    memset(&shared, 0, sizeof(shared));
    decode_hex(seed, k_kem_kats[2].sk_seed_hex, 64U);
    (void)selene3_keygen_derand(pk_bytes, dk, seed);
    (void)selene3_pk_parse(&shared.pk, pk_bytes);
    (void)selene3_sk_expand(&shared.sk, seed);

    for (i = 0U; i < 4U; i++) {
        if (pthread_create(&threads[i], NULL, concurrency_worker, &shared) != 0) {
            check_true("pthread_create", 0);
            return;
        }
    }
    for (i = 0U; i < 4U; i++) {
        (void)pthread_join(threads[i], NULL);
    }
    check_true("multi-threaded shared pk/sk encaps & decaps", shared.failed == 0);
    selene3_sk_zeroize(&shared.sk);
}
#endif

/* =========================================================================
 * 6. Cross-Language KAT Dumper (--dump-kat) & Latency Benchmark (--bench)
 * ========================================================================= */

static int dump_kat_for_tier(const char *tier_arg, int full_mode) {
    static uint8_t pk[SELENE5_PUBLIC_KEY_SIZE];
    static uint8_t ct[SELENE5_CIPHERTEXT_SIZE];
    static uint8_t ct_mut[SELENE5_CIPHERTEXT_SIZE];
    uint8_t seed[64], dk[64], coins[33];
    uint8_t ss[32], rej_u0[32], rej_utrail[32], rej_vtail[32];
    uint8_t pk_sha[32], ct_sha[32];
    size_t idx, i;

    if (tier_arg != NULL) {
        if (strcmp(tier_arg, "pqclean") != 0 && strcmp(tier_arg, "supercop") != 0) {
            if (selene_set_tier(tier_arg) != 0) {
                return 2;
            }
        }
    }

    /* 1. All 5 Voronoi boundary tie KATs */
    for (i = 0U; i < 5U; i++) {
        uint32_t m24 = selene_leech_decode_block(k_voronoi_kats[i].w);
        printf("VORONOI_%s=%06x\n", k_voronoi_kats[i].name, (unsigned int)m24);
    }

    /* 2. All 6 canonical KEM KATs */
    for (idx = 0U; idx < 6U; idx++) {
        const kem_kat_vec_t *v = &k_kem_kats[idx];
        char keybuf[64];

        decode_hex(seed, v->sk_seed_hex, 64U);
        decode_hex(coins, v->coins_hex, 33U);

        if (tier_arg != NULL && strcmp(tier_arg, "pqclean") == 0) {
            if (v->level == 1) {
                (void)PQCLEAN_SELENE1_CLEAN_crypto_kem_keypair_derand(pk, dk, seed);
                (void)PQCLEAN_SELENE1_CLEAN_crypto_kem_enc_derand(ct, ss, pk, coins);
            } else if (v->level == 3) {
                (void)PQCLEAN_SELENE3_CLEAN_crypto_kem_keypair_derand(pk, dk, seed);
                (void)PQCLEAN_SELENE3_CLEAN_crypto_kem_enc_derand(ct, ss, pk, coins);
            } else {
                (void)PQCLEAN_SELENE5_CLEAN_crypto_kem_keypair_derand(pk, dk, seed);
                (void)PQCLEAN_SELENE5_CLEAN_crypto_kem_enc_derand(ct, ss, pk, coins);
            }
        } else if (tier_arg != NULL && strcmp(tier_arg, "supercop") == 0) {
            if (v->level == 1) {
                (void)sc_selene1_keygen_derand_impl(pk, dk, seed);
                (void)sc_selene1_encaps_derand_impl(ct, ss, pk, coins);
            } else if (v->level == 3) {
                (void)sc_selene3_keygen_derand_impl(pk, dk, seed);
                (void)sc_selene3_encaps_derand_impl(ct, ss, pk, coins);
            } else {
                (void)sc_selene5_keygen_derand_impl(pk, dk, seed);
                (void)sc_selene5_encaps_derand_impl(ct, ss, pk, coins);
            }
        } else {
            if (v->level == 1) {
                (void)selene1_keygen_derand(pk, dk, seed);
                (void)selene1_encaps_derand(ct, ss, pk, coins);
            } else if (v->level == 3) {
                (void)selene3_keygen_derand(pk, dk, seed);
                (void)selene3_encaps_derand(ct, ss, pk, coins);
            } else {
                (void)selene5_keygen_derand(pk, dk, seed);
                (void)selene5_encaps_derand(ct, ss, pk, coins);
            }
        }

        memcpy(ct_mut, ct, v->ct_bytes);
        ct_mut[0] ^= 0x01U;
        if (v->level == 1) {
            (void)selene1_decaps_seed(rej_u0, ct_mut, dk);
        } else if (v->level == 3) {
            (void)selene3_decaps_seed(rej_u0, ct_mut, dk);
        } else {
            (void)selene5_decaps_seed(rej_u0, ct_mut, dk);
        }

        memcpy(ct_mut, ct, v->ct_bytes);
        if (v->du == 12U) {
            ct_mut[0] = 0x81U;
            ct_mut[1] = (uint8_t)((ct_mut[1] & 0xF0U) | 0x0DU);
        } else {
            ct_mut[v->u_bytes - 1U] ^= 0x80U;
        }
        if (v->level == 1) {
            (void)selene1_decaps_seed(rej_utrail, ct_mut, dk);
        } else if (v->level == 3) {
            (void)selene3_decaps_seed(rej_utrail, ct_mut, dk);
        } else {
            (void)selene5_decaps_seed(rej_utrail, ct_mut, dk);
        }

        memcpy(ct_mut, ct, v->ct_bytes);
        ct_mut[v->ct_bytes - 1U] ^= 0x01U;
        if (v->level == 1) {
            (void)selene1_decaps_seed(rej_vtail, ct_mut, dk);
        } else if (v->level == 3) {
            (void)selene3_decaps_seed(rej_vtail, ct_mut, dk);
        } else {
            (void)selene5_decaps_seed(rej_vtail, ct_mut, dk);
        }

        sha256_sum(pk_sha, pk, v->pk_bytes);
        sha256_sum(ct_sha, ct, v->ct_bytes);

        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_PK_SHA256", v->level, v->index);
        print_hex_kv(keybuf, pk_sha, 32U);
        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_CT_SHA256", v->level, v->index);
        print_hex_kv(keybuf, ct_sha, 32U);
        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_SS", v->level, v->index);
        print_hex_kv(keybuf, ss, 32U);
        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_REJ_U0", v->level, v->index);
        print_hex_kv(keybuf, rej_u0, 32U);
        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_REJ_UTRAIL", v->level, v->index);
        print_hex_kv(keybuf, rej_utrail, 32U);
        (void)snprintf(keybuf, sizeof(keybuf), "SELENE%d_%d_REJ_VTAIL", v->level, v->index);
        print_hex_kv(keybuf, rej_vtail, 32U);
    }

    if (full_mode) {
        uint64_t rng = 0x5E1E4ECFA0002026ULL;
        size_t t;
        for (t = 0U; t < 12U; t++) {
            int lvl = (t < 4U) ? 1 : ((t < 8U) ? 3 : 5);
            size_t pk_len = (lvl == 1) ? SELENE1_PUBLIC_KEY_SIZE
                                       : ((lvl == 3) ? SELENE3_PUBLIC_KEY_SIZE : SELENE5_PUBLIC_KEY_SIZE);
            size_t ct_len = (lvl == 1) ? SELENE1_CIPHERTEXT_SIZE
                                       : ((lvl == 3) ? SELENE3_CIPHERTEXT_SIZE : SELENE5_CIPHERTEXT_SIZE);
            char keybuf[64];

            for (i = 0U; i < 64U; i++) {
                seed[i] = (uint8_t)(xorshift64_next(&rng) & 0xFFULL);
            }
            for (i = 0U; i < 33U; i++) {
                coins[i] = (uint8_t)(xorshift64_next(&rng) & 0xFFULL);
            }
            if (lvl == 1) {
                (void)selene1_keygen_derand(pk, dk, seed);
                (void)selene1_encaps_derand(ct, ss, pk, coins);
            } else if (lvl == 3) {
                (void)selene3_keygen_derand(pk, dk, seed);
                (void)selene3_encaps_derand(ct, ss, pk, coins);
            } else {
                (void)selene5_keygen_derand(pk, dk, seed);
                (void)selene5_encaps_derand(ct, ss, pk, coins);
            }
            sha256_sum(pk_sha, pk, pk_len);
            sha256_sum(ct_sha, ct, ct_len);
            (void)snprintf(keybuf, sizeof(keybuf), "FULL_RND_%zu_PK_SHA256", t);
            print_hex_kv(keybuf, pk_sha, 32U);
            (void)snprintf(keybuf, sizeof(keybuf), "FULL_RND_%zu_CT_SHA256", t);
            print_hex_kv(keybuf, ct_sha, 32U);
            (void)snprintf(keybuf, sizeof(keybuf), "FULL_RND_%zu_SS", t);
            print_hex_kv(keybuf, ss, 32U);
        }
    }

    if (tier_arg != NULL && (strcmp(tier_arg, "pqclean") == 0 || strcmp(tier_arg, "supercop") == 0)) {
        printf("_meta_tier=%s\n", tier_arg);
        printf("_meta_tier_code=1\n");
    } else {
        printf("_meta_tier=%s\n", selene_tier());
        printf("_meta_tier_code=%d\n", (int)selene_tier_code());
    }
    return 0;
}

static uint64_t bench_now_ns(void) {
#if defined(_WIN32)
    LARGE_INTEGER freq, now;
    uint64_t q, f;
    (void)QueryPerformanceFrequency(&freq);
    (void)QueryPerformanceCounter(&now);
    q = (uint64_t)now.QuadPart;
    f = (uint64_t)freq.QuadPart;
    return (q / f) * 1000000000ULL + ((q % f) * 1000000000ULL) / f;
#else
    struct timespec ts;
    (void)clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ULL + (uint64_t)ts.tv_nsec;
#endif
}

#if defined(_MSC_VER) && defined(_M_X64)
#define SELENE_HAS_RDTSC 1
static uint64_t bench_cycles(void) {
    return (uint64_t)__rdtsc();
}
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
#define SELENE_HAS_RDTSC 1
static uint64_t bench_cycles(void) {
    uint32_t lo = 0U, hi = 0U;
    __asm__ __volatile__("lfence\n\trdtsc" : "=a"(lo), "=d"(hi) : : "memory");
    return ((uint64_t)hi << 32U) | (uint64_t)lo;
}
#else
#define SELENE_HAS_RDTSC 0
static uint64_t bench_cycles(void) {
    return 0ULL;
}
#endif

#define SELENE_BENCH_OP(label, init_iters, call_expr) \
    do { \
        size_t iters_ = (init_iters); \
        uint64_t ns_elapsed_ = 0ULL; \
        uint64_t cyc_elapsed_ = 0ULL; \
        for (;;) { \
            size_t i_; \
            uint64_t t0_ = bench_now_ns(); \
            uint64_t c0_ = bench_cycles(); \
            for (i_ = 0U; i_ < iters_; i_++) { \
                call_expr; \
            } \
            cyc_elapsed_ = bench_cycles() - c0_; \
            ns_elapsed_ = bench_now_ns() - t0_; \
            if (ns_elapsed_ >= 120000000ULL || iters_ >= (1U << 24U)) { \
                break; \
            } \
            if (ns_elapsed_ < 12000000ULL) { \
                iters_ *= 8U; \
            } else { \
                iters_ *= 2U; \
            } \
        } \
        if (ns_elapsed_ > 0ULL) { \
            uint64_t ns_x100_ = (ns_elapsed_ * 100ULL + (uint64_t)(iters_ / 2U)) / (uint64_t)iters_; \
            uint64_t ops_x10_ = ((uint64_t)iters_ * 10000000000ULL + (ns_elapsed_ / 2ULL)) / ns_elapsed_; \
            if (SELENE_HAS_RDTSC) { \
                uint64_t cyc_x10_ = (cyc_elapsed_ * 10ULL + (uint64_t)(iters_ / 2U)) / (uint64_t)iters_; \
                printf("  %-24s : %7llu.%02llu ns/op | %8llu.%llu cycles/op | %7llu.%llu ops/s\n", \
                       (label), \
                       (unsigned long long)(ns_x100_ / 100ULL), (unsigned long long)(ns_x100_ % 100ULL), \
                       (unsigned long long)(cyc_x10_ / 10ULL), (unsigned long long)(cyc_x10_ % 10ULL), \
                       (unsigned long long)(ops_x10_ / 10ULL), (unsigned long long)(ops_x10_ % 10ULL)); \
            } else { \
                printf("  %-24s : %7llu.%02llu ns/op | %7llu.%llu ops/s\n", \
                       (label), \
                       (unsigned long long)(ns_x100_ / 100ULL), (unsigned long long)(ns_x100_ % 100ULL), \
                       (unsigned long long)(ops_x10_ / 10ULL), (unsigned long long)(ops_x10_ % 10ULL)); \
            } \
        } \
    } while (0)

static void run_benchmarks(void) {
    static uint8_t pk1[SELENE1_PUBLIC_KEY_SIZE], ct1[SELENE1_CIPHERTEXT_SIZE];
    static uint8_t pk3[SELENE3_PUBLIC_KEY_SIZE], ct3[SELENE3_CIPHERTEXT_SIZE];
    static uint8_t pk5[SELENE5_PUBLIC_KEY_SIZE], ct5[SELENE5_CIPHERTEXT_SIZE];
    static selene1_pk_t epk1;
    static selene1_sk_t esk1;
    static selene3_pk_t epk3;
    static selene3_sk_t esk3;
    static selene5_pk_t epk5;
    static selene5_sk_t esk5;
    static int16_t poly_a[288], poly_b[288];
    uint16_t leech_w[24];
    uint64_t kst[25] = {1ULL, 2ULL, 3ULL, 4ULL, 5ULL};
    uint8_t seed[64] = {0x11U};
    uint8_t dk[64] = {0U};
    uint8_t coins[33] = {0x22U};
    uint8_t ss[32] = {0U};
    size_t i;

    for (i = 0U; i < SELENE_N; i++) {
        poly_a[i] = (int16_t)((i * 197U + 13U) % (unsigned int)SELENE_Q);
        poly_b[i] = 0;
    }
    selene_leech_encode_block(leech_w, 0x8852DBU);

    (void)selene1_keygen_derand(pk1, dk, seed);
    (void)selene1_pk_parse(&epk1, pk1);
    (void)selene1_sk_expand(&esk1, seed);
    (void)selene1_encaps_pk_derand(ct1, ss, &epk1, coins);

    (void)selene3_keygen_derand(pk3, dk, seed);
    (void)selene3_pk_parse(&epk3, pk3);
    (void)selene3_sk_expand(&esk3, seed);
    (void)selene3_encaps_pk_derand(ct3, ss, &epk3, coins);

    (void)selene5_keygen_derand(pk5, dk, seed);
    (void)selene5_pk_parse(&epk5, pk5);
    (void)selene5_sk_expand(&esk5, seed);
    (void)selene5_encaps_pk_derand(ct5, ss, &epk5, coins);

    printf("Benchmarking SELENE v%s [active tier: %s]\n", selene_version(), selene_tier());

    SELENE_BENCH_OP("KeccakF1600", 16384U, selene_dispatch_keccak_f1600(kst));
    SELENE_BENCH_OP("NTT288", 8192U, selene_dispatch_ntt288(poly_b, poly_a));
    SELENE_BENCH_OP("InvNTT288", 8192U, selene_dispatch_intt288(poly_b, poly_a));
    SELENE_BENCH_OP("LeechEncode24", 16384U, selene_leech_encode_block(leech_w, 0x8852DBU));
    SELENE_BENCH_OP("LeechDecode24", 2048U, g_bench_sink ^= (uint8_t)selene_leech_decode_block(leech_w));

    SELENE_BENCH_OP("SELENE-1_KeyGen", 256U, (void)selene1_keygen_derand(pk1, dk, seed));
    SELENE_BENCH_OP("SELENE-1_Encaps", 256U, (void)selene1_encaps_derand(ct1, ss, pk1, coins));
    SELENE_BENCH_OP("SELENE-1_EncapsPK", 512U, (void)selene1_encaps_pk_derand(ct1, ss, &epk1, coins));
    SELENE_BENCH_OP("SELENE-1_Decaps", 256U, (void)selene1_decaps(ss, ct1, &esk1));
    SELENE_BENCH_OP("SELENE-1_DecapsSeed", 128U, (void)selene1_decaps_seed(ss, ct1, seed));

    SELENE_BENCH_OP("SELENE-3_KeyGen", 128U, (void)selene3_keygen_derand(pk3, dk, seed));
    SELENE_BENCH_OP("SELENE-3_Encaps", 128U, (void)selene3_encaps_derand(ct3, ss, pk3, coins));
    SELENE_BENCH_OP("SELENE-3_EncapsPK", 256U, (void)selene3_encaps_pk_derand(ct3, ss, &epk3, coins));
    SELENE_BENCH_OP("SELENE-3_Decaps", 128U, (void)selene3_decaps(ss, ct3, &esk3));
    SELENE_BENCH_OP("SELENE-3_DecapsSeed", 64U, (void)selene3_decaps_seed(ss, ct3, seed));

    SELENE_BENCH_OP("SELENE-5_KeyGen", 128U, (void)selene5_keygen_derand(pk5, dk, seed));
    SELENE_BENCH_OP("SELENE-5_Encaps", 128U, (void)selene5_encaps_derand(ct5, ss, pk5, coins));
    SELENE_BENCH_OP("SELENE-5_EncapsPK", 256U, (void)selene5_encaps_pk_derand(ct5, ss, &epk5, coins));
    SELENE_BENCH_OP("SELENE-5_Decaps", 128U, (void)selene5_decaps(ss, ct5, &esk5));
    SELENE_BENCH_OP("SELENE-5_DecapsSeed", 64U, (void)selene5_decaps_seed(ss, ct5, seed));

    g_bench_sink ^= (uint8_t)((uint32_t)kst[0] ^ (uint32_t)(uint16_t)poly_b[0] ^ (uint32_t)ss[0]);
    selene1_sk_zeroize(&esk1);
    selene3_sk_zeroize(&esk3);
    selene5_sk_zeroize(&esk5);
}

/* =========================================================================
 * 7. Main Entry Point
 * ========================================================================= */

int main(int argc, char **argv) {
    static const selene_tier_t all_tiers[4] = {
        SELENE_TIER_PUREC,
        SELENE_TIER_AVX2,
        SELENE_TIER_AVX512,
        SELENE_TIER_ARM64
    };
    const char *avail[8];
    size_t num_avail, t;
    int i;

    (void)setvbuf(stdout, NULL, _IONBF, 0);

    if (argc >= 2 && strcmp(argv[1], "--dump-kat") == 0) {
        const char *tier_arg = NULL;
        int full_mode = 0;
        for (i = 2; i < argc; i++) {
            if (strcmp(argv[i], "--full") == 0) {
                full_mode = 1;
            } else if (strncmp(argv[i], "--", 2) != 0 && tier_arg == NULL) {
                tier_arg = argv[i];
            }
        }
        return dump_kat_for_tier(tier_arg, full_mode);
    }

    if (argc >= 2 && strcmp(argv[1], "--bench") == 0) {
        for (i = 2; i < argc; i++) {
            const char *tname = argv[i];
            if (strncmp(tname, "--tier=", 7) == 0) {
                tname += 7;
            }
            if (strncmp(tname, "--", 2) != 0) {
                if (selene_set_tier(tname) != 0) {
                    (void)fprintf(stderr, "Unsupported tier: %s\n", tname);
                    return 2;
                }
            }
        }
        run_benchmarks();
        return 0;
    }

    if (argc >= 2 && strncmp(argv[1], "--tier=", 7) == 0) {
        if (selene_set_tier(argv[1] + 7) != 0) {
            return 2;
        }
        run_benchmarks();
        return 0;
    }

    /* 1. Exact Version Manifest & Tier Introspection Checks */
    check_true("selene_version == 0.1.0", strcmp(selene_version(), "0.1.0") == 0);
    check_true("SELENE_VERSION == 0.1.0", strcmp(SELENE_VERSION, "0.1.0") == 0);
    check_true("SELENE_VERSION_MAJOR == 0", SELENE_VERSION_MAJOR == 0);
    check_true("SELENE_VERSION_MINOR == 1", SELENE_VERSION_MINOR == 1);
    check_true("SELENE_VERSION_PATCH == 0", SELENE_VERSION_PATCH == 0);

    num_avail = selene_available_tiers(avail, 8U);
    check_true("selene_available_tiers >= 1", num_avail >= 1U && selene_available_tiers(NULL, 0U) == num_avail);

    for (i = 0; i <= 4; i++) {
        selene_tier_t tc = (selene_tier_t)i;
        int rc = selene_set_tier_code(tc);
        if (selene_tier_supported(tc)) {
            check_true("selene_set_tier_code supported", rc == 0);
        } else {
            check_true("selene_set_tier_code unsupported", rc == -1);
        }
    }
    check_true("selene_set_tier_code(-1)", selene_set_tier_code((selene_tier_t)-1) == -1);
    check_true("selene_set_tier_code(99)", selene_set_tier_code((selene_tier_t)99) == -1);
    check_true("selene_set_tier(purec)", selene_set_tier("purec") == 0 && strcmp(selene_tier(), "purec") == 0);
    check_true("selene_set_tier(purego)", selene_set_tier("purego") == 0 && strcmp(selene_tier(), "purec") == 0);
    check_true("selene_set_tier(SCALAR)", selene_set_tier("  SCALAR ") == 0 && strcmp(selene_tier(), "purec") == 0);
    check_true("selene_set_tier(gpr)", selene_set_tier("gpr") == 0 && strcmp(selene_tier(), "purec") == 0);
    check_true("selene_use_hardware_acceleration(purec) == false", !selene_use_hardware_acceleration());
    check_true("selene_set_tier(empty -> auto)", selene_set_tier("") == 0);
    check_true("selene_set_tier(whitespace -> auto)", selene_set_tier("  \t\n ") == 0);
    check_true("selene_set_tier(auto)", selene_set_tier("auto") == 0);
    {
        static const struct {
            const char *alias;
            selene_tier_t id;
        } alias_map[] = {
            {"avx2", SELENE_TIER_AVX2},
            {"vex", SELENE_TIER_AVX2},
            {"avx512", SELENE_TIER_AVX512},
            {"evex", SELENE_TIER_AVX512},
            {"arm64", SELENE_TIER_ARM64},
            {"neon", SELENE_TIER_ARM64},
            {"asimd", SELENE_TIER_ARM64},
            {"armcrypto", SELENE_TIER_ARM64},
            {"sve", SELENE_TIER_ARM64},
            {"sve2", SELENE_TIER_ARM64}
        };
        size_t a_idx;
        for (a_idx = 0U; a_idx < sizeof(alias_map) / sizeof(alias_map[0]); a_idx++) {
            int rc = selene_set_tier(alias_map[a_idx].alias);
            if (selene_tier_supported(alias_map[a_idx].id)) {
                check_true("supported tier alias accepted",
                           rc == 0 && selene_tier_code() == alias_map[a_idx].id);
            } else {
                check_true("unsupported tier alias rejected", rc == -1);
            }
        }
    }
    check_true("selene_set_tier(invalid)", selene_set_tier("nonexistent") == -1);
    check_true("selene_set_tier(multi_token)", selene_set_tier("purec avx2") == -1);
    check_true("selene_set_tier(too_long)",
               selene_set_tier("0123456789012345678901234567890123456789") == -1);
    check_true("selene_set_tier(NULL)", selene_set_tier(NULL) == -1);

#if !defined(_WIN32)
    (void)setenv("SELENE_FORCE_TIER", "purec", 1);
    check_true("env SELENE_FORCE_TIER=purec",
               selene_set_tier("auto") == 0 && selene_tier_code() == SELENE_TIER_PUREC);
    (void)setenv("SELENE_FORCE_TIER", "invalid_tier_xyz", 1);
    check_true("env SELENE_FORCE_TIER=invalid fallback", selene_set_tier("auto") == 0);
    (void)unsetenv("SELENE_FORCE_TIER");

    (void)setenv("SELENE_TIER", "purec", 1);
    check_true("env SELENE_TIER=purec",
               selene_set_tier("auto") == 0 && selene_tier_code() == SELENE_TIER_PUREC);
    (void)unsetenv("SELENE_TIER");
#endif

    (void)selene_set_tier("auto");
    printf("SELENE v%s | Active hardware tier: %s (hw_accel=%d)\n",
           selene_version(), selene_tier(), selene_use_hardware_acceleration() ? 1 : 0);

    /* 2. Full KAT + Lattice + Canonicality + Invariant Suite Across Every Available Tier */
    for (t = 0U; t < sizeof(all_tiers) / sizeof(all_tiers[0]); t++) {
        selene_tier_t tier = all_tiers[t];
        if (!selene_tier_supported(tier)) {
            continue;
        }
        check_true("set tier", selene_set_tier_code(tier) == 0);
        printf("Testing tier: %-8s ... ", selene_tier());
        (void)fflush(stdout);
        check_true("selene_selftest", selene_selftest() == 0);
        test_voronoi_ntt_and_zero_div();
        test_kem_kats_and_packages();
        test_pk_canonicality_and_null_guards();
        test_four_crypto_invariants();
        printf("OK\n");
    }

    /* 3. Pairwise Cross-Tier Matrix & Multi-Threaded Concurrency */
    {
        uint64_t st1[25], st4[25][4], st2[25][2];
        size_t kw;
        for (kw = 0U; kw < 25U; kw++) {
            uint64_t v = ((uint64_t)(kw + 1U)) * 0x9E3779B97F4A7C15ULL;
            st1[kw] = v;
            st4[kw][0] = v;
            st4[kw][1] = v;
            st4[kw][2] = v;
            st4[kw][3] = v;
            st2[kw][0] = v;
            st2[kw][1] = v;
        }
        selene_keccak_f1600_purec(st1);
        selene_keccak_f1600_x4_purec(st4);
        selene_keccak_f1600_x2_purec(st2);
        for (kw = 0U; kw < 25U; kw++) {
            check_true("keccak_f1600_x4_purec parity",
                       st4[kw][0] == st1[kw] && st4[kw][3] == st1[kw]);
            check_true("keccak_f1600_x2_purec parity",
                       st2[kw][0] == st1[kw] && st2[kw][1] == st1[kw]);
        }
    }
    test_pairwise_tier_matrix();
    printf("Cross-tier KAT & Leech Voronoi parity ... OK\n");

#if SELENE_HAS_PTHREAD_TEST
    (void)selene_set_tier_code(SELENE_TIER_AUTO);
    test_multithreaded_concurrency();
    printf("Multi-threaded pthread concurrency ... OK\n");
#endif

    (void)selene_set_tier_code(SELENE_TIER_AUTO);
    if (g_failures != 0) {
        (void)fprintf(stderr, "FAILED: %d check(s) failed.\n", g_failures);
        return 1;
    }
    printf("ALL TESTS PASSED.\n");
    return 0;
}
