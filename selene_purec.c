/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(_WIN32)
#ifndef _DEFAULT_SOURCE
#define _DEFAULT_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _BSD_SOURCE
#define _BSD_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#endif

#include "selene_internal.h"
#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <bcrypt.h>
#if defined(_MSC_VER)
#pragma comment(lib, "bcrypt.lib")
#endif
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
/* arc4random_buf declared via <stdlib.h> */
#else
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#if defined(__linux__) && defined(__has_include)
#if __has_include(<sys/random.h>)
#include <sys/random.h>
#define SELENE_HAS_SYS_RANDOM 1
#endif
#endif
#endif

/* =========================================================================
 * 1. Cross-Platform OS CSPRNG & Stack Frame Scrubber
 * ========================================================================= */

int selene_randombytes(uint8_t *buf, size_t len) {
    if (len == 0U) {
        return 0;
    }
    if (buf == NULL) {
        return -1;
    }
#if defined(_WIN32)
    {
        size_t off = 0U;
        while (off < len) {
            size_t rem = len - off;
            ULONG chunk = (rem > 0x40000000U) ? 0x40000000UL : (ULONG)rem;
            NTSTATUS st = BCryptGenRandom(NULL, buf + off, chunk, BCRYPT_USE_SYSTEM_PREFERRED_RNG);
            if (st < 0) {
                selene_secure_wipe(buf, len);
                return -1;
            }
            off += (size_t)chunk;
        }
        return 0;
    }
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
    arc4random_buf(buf, len);
    return 0;
#else
    {
        size_t off = 0U;
#if defined(SELENE_HAS_SYS_RANDOM)
        while (off < len) {
            ssize_t got = getrandom(buf + off, len - off, 0U);
            if (got > 0) {
                off += (size_t)got;
            } else if (got < 0 && errno == EINTR) {
                continue;
            } else {
                break;
            }
        }
        if (off == len) {
            return 0;
        }
#endif
        {
            int fd = open("/dev/urandom", O_RDONLY); /* Flawfinder: ignore */
            if (fd < 0) {
                selene_secure_wipe(buf, len);
                return -1;
            }
            while (off < len) {
                ssize_t got = read(fd, buf + off, len - off); /* Flawfinder: ignore */
                if (got > 0) {
                    off += (size_t)got;
                } else if (got < 0 && errno == EINTR) {
                    continue;
                } else {
                    (void)close(fd);
                    selene_secure_wipe(buf, len);
                    return -1;
                }
            }
            (void)close(fd);
            return 0;
        }
    }
#endif
}

SELENE_NOINLINE_NOCLONE SELENE_NO_STACK_PROTECTOR void selene_wipe_c_stack(void) {
    uint64_t frame[6144];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    selene_secure_wipe(frame, sizeof(frame));
#endif
}

static SELENE_NOINLINE_NOCLONE SELENE_NO_STACK_PROTECTOR void selene_wipe_kernel_stack(void) {
    uint64_t frame[1536];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    selene_secure_wipe(frame, sizeof(frame));
#endif
}

/* =========================================================================
 * 2. Portable Keccak-f[1600] (x1, x2, x4) & Incremental FIPS 202 SHAKE256
 * ========================================================================= */

void selene_keccak_f1600_purec(uint64_t state[25]) {
    static const uint8_t pi_lane[24] = {
        10U,  7U, 11U, 17U, 18U,  3U,  5U, 16U,
         8U, 21U, 24U,  4U, 15U, 23U, 19U, 13U,
        12U,  2U, 20U, 14U, 22U,  9U,  6U,  1U
    };
    static const uint8_t rho_rot[24] = {
         1U,  3U,  6U, 10U, 15U, 21U, 28U, 36U,
        45U, 55U,  2U, 14U, 27U, 41U, 56U,  8U,
        25U, 43U, 62U, 18U, 39U, 61U, 20U, 44U
    };
    static const uint8_t mod5[10] = {0U, 1U, 2U, 3U, 4U, 0U, 1U, 2U, 3U, 4U};
    uint64_t bc[5];
    uint64_t t;
    size_t rnd, i, j;

    for (rnd = 0U; rnd < 24U; rnd++) {
        for (i = 0U; i < 5U; i++) {
            bc[i] = state[i] ^ state[i + 5U] ^ state[i + 10U] ^ state[i + 15U] ^ state[i + 20U];
        }
        for (i = 0U; i < 5U; i++) {
            t = bc[mod5[i + 4U]] ^ selene_rotl64(bc[mod5[i + 1U]], 1U);
            for (j = 0U; j < 25U; j += 5U) {
                state[j + i] ^= t;
            }
        }

        t = state[1U];
        for (i = 0U; i < 24U; i++) {
            size_t dst = (size_t)pi_lane[i];
            uint64_t next = state[dst];
            state[dst] = selene_rotl64(t, (unsigned int)rho_rot[i]);
            t = next;
        }

        for (j = 0U; j < 25U; j += 5U) {
            for (i = 0U; i < 5U; i++) {
                bc[i] = state[j + i];
            }
            for (i = 0U; i < 5U; i++) {
                state[j + i] ^= (~bc[mod5[i + 1U]]) & bc[mod5[i + 2U]];
            }
        }

        state[0U] ^= selene_keccak_rc[rnd];
    }

    selene_secure_wipe(bc, sizeof(bc));
    t = 0ULL;
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(t));
#endif
    (void)t;
}

void selene_keccak_f1600_x4_purec(uint64_t states[25][4]) {
    uint64_t st[25];
    size_t lane, i;
    for (lane = 0U; lane < 4U; lane++) {
        for (i = 0U; i < 25U; i++) {
            st[i] = states[i][lane];
        }
        selene_keccak_f1600_purec(st);
        for (i = 0U; i < 25U; i++) {
            states[i][lane] = st[i];
        }
    }
    selene_secure_wipe(st, sizeof(st));
}

void selene_keccak_f1600_x2_purec(uint64_t states[25][2]) {
    uint64_t st[25];
    size_t lane, i;
    for (lane = 0U; lane < 2U; lane++) {
        for (i = 0U; i < 25U; i++) {
            st[i] = states[i][lane];
        }
        selene_keccak_f1600_purec(st);
        for (i = 0U; i < 25U; i++) {
            states[i][lane] = st[i];
        }
    }
    selene_secure_wipe(st, sizeof(st));
}

void selene_shake256_init(selene_shake256_ctx *ctx) {
    memset(ctx, 0, sizeof(*ctx));
}

void selene_shake256_absorb(selene_shake256_ctx *ctx, const uint8_t *in, size_t in_len) {
    size_t off = 0U;
    size_t w;

    if (in == NULL || in_len == 0U || ctx->squeezing != 0) {
        return;
    }

    if (ctx->pos > 0U && ctx->pos < SELENE_SHAKE256_RATE) {
        size_t take = SELENE_SHAKE256_RATE - ctx->pos;
        if (take > in_len) {
            take = in_len;
        }
        memcpy(&ctx->buf[ctx->pos], in, take);
        ctx->pos += take;
        off += take;
        if (ctx->pos == SELENE_SHAKE256_RATE) {
            for (w = 0U; w < 17U; w++) {
                ctx->st[w] ^= selene_load_le64(&ctx->buf[w * 8U]);
            }
            selene_dispatch_keccak_f1600(ctx->st);
            selene_secure_wipe(ctx->buf, sizeof(ctx->buf));
            ctx->pos = 0U;
        }
    }

    while (off + SELENE_SHAKE256_RATE <= in_len) {
        for (w = 0U; w < 17U; w++) {
            ctx->st[w] ^= selene_load_le64(&in[off + w * 8U]);
        }
        selene_dispatch_keccak_f1600(ctx->st);
        off += SELENE_SHAKE256_RATE;
    }

    if (off < in_len) {
        size_t rem = in_len - off;
        memcpy(ctx->buf, &in[off], rem);
        ctx->pos = rem;
    }
}

static void selene_shake256_finalize(selene_shake256_ctx *ctx) {
    size_t w;
    if (ctx->squeezing != 0 || ctx->pos >= SELENE_SHAKE256_RATE) {
        return;
    }
    memset(&ctx->buf[ctx->pos], 0, SELENE_SHAKE256_RATE - ctx->pos);
    ctx->buf[ctx->pos] ^= 0x1FU;
    ctx->buf[SELENE_SHAKE256_RATE - 1U] ^= 0x80U;

    for (w = 0U; w < 17U; w++) {
        ctx->st[w] ^= selene_load_le64(&ctx->buf[w * 8U]);
    }
    selene_dispatch_keccak_f1600(ctx->st);
    for (w = 0U; w < 17U; w++) {
        selene_store_le64(&ctx->buf[w * 8U], ctx->st[w]);
    }
    ctx->pos = 0U;
    ctx->squeezing = 1;
}

void selene_shake256_squeeze(selene_shake256_ctx *ctx, uint8_t *out, size_t out_len) {
    size_t off = 0U;
    size_t w;

    if (ctx->squeezing == 0) {
        selene_shake256_finalize(ctx);
    }
    if (out == NULL || out_len == 0U) {
        return;
    }
    while (off < out_len) {
        if (ctx->pos < SELENE_SHAKE256_RATE) {
            size_t avail = SELENE_SHAKE256_RATE - ctx->pos;
            size_t rem = out_len - off;
            size_t take = (avail < rem) ? avail : rem;
            memcpy(&out[off], &ctx->buf[ctx->pos], take);
            selene_secure_wipe(&ctx->buf[ctx->pos], take);
            ctx->pos += take;
            off += take;
            continue;
        }
        if (out_len - off >= SELENE_SHAKE256_RATE) {
            selene_dispatch_keccak_f1600(ctx->st);
            for (w = 0U; w < 17U; w++) {
                selene_store_le64(&out[off + w * 8U], ctx->st[w]);
            }
            off += SELENE_SHAKE256_RATE;
            ctx->pos = SELENE_SHAKE256_RATE;
            continue;
        }
        selene_dispatch_keccak_f1600(ctx->st);
        for (w = 0U; w < 17U; w++) {
            selene_store_le64(&ctx->buf[w * 8U], ctx->st[w]);
        }
        ctx->pos = 0U;
    }
}

void selene_shake256(uint8_t *out, size_t out_len, const uint8_t *in, size_t in_len) {
    selene_shake256_ctx ctx;
    selene_shake256_init(&ctx);
    selene_shake256_absorb(&ctx, in, in_len);
    selene_shake256_finalize(&ctx);
    selene_shake256_squeeze(&ctx, out, out_len);
    selene_secure_wipe(&ctx, sizeof(ctx));
}

/* =========================================================================
 * 3. Division-Free Modular Arithmetic, SplitRank Compression & Bit Packing
 * ========================================================================= */

static inline int16_t selene_add_mod_q(int16_t a, int16_t b) {
    int32_t s = (int32_t)a + (int32_t)b - SELENE_Q;
    uint32_t mask = selene_sra31_u32(s);
    return (int16_t)(s + (int32_t)((uint32_t)SELENE_Q & mask));
}

static inline int16_t selene_sub_mod_q(int16_t a, int16_t b) {
    int32_t d = (int32_t)a - (int32_t)b;
    uint32_t mask = selene_sra31_u32(d);
    return (int16_t)(d + (int32_t)((uint32_t)SELENE_Q & mask));
}

static inline int16_t selene_half_mod_q(int16_t a) {
    uint32_t v = (uint32_t)(uint16_t)a;
    uint32_t odd_mask = 0U - (v & 1U);
    return (int16_t)((v + ((uint32_t)SELENE_Q & odd_mask)) >> 1U);
}

static inline int16_t selene_barrett_reduce_q(int32_t x) {
    int32_t q_est = (int32_t)(((uint64_t)(uint32_t)x * SELENE_BARRETT_MULT26) >> SELENE_BARRETT_SHIFT26);
    int32_t r = x - q_est * SELENE_Q - SELENE_Q;
    uint32_t mask = selene_sra31_u32(r);
    return (int16_t)(r + (int32_t)((uint32_t)SELENE_Q & mask));
}

static inline int16_t selene_mul_mod_q(int16_t a, int16_t b) {
    return selene_barrett_reduce_q((int32_t)a * (int32_t)b);
}

static inline uint16_t selene_compress_d_splitrank(int16_t x, unsigned int d) {
    uint64_t num = ((uint64_t)(uint16_t)x << d) + ((uint64_t)SELENE_Q >> 1U);
    uint64_t q_est = (num * SELENE_SPLITRANK_MULT36) >> SELENE_SPLITRANK_SHIFT36;
    uint64_t prod = q_est * (uint64_t)SELENE_Q;
    uint64_t borrow = (num - prod) >> 63U;
    q_est -= borrow;
    return (uint16_t)(q_est & ((1ULL << d) - 1ULL));
}

static inline int16_t selene_decompress_d(uint16_t c, unsigned int d) {
    return (int16_t)(((uint32_t)c * (uint32_t)SELENE_Q + (1U << (d - 1U))) >> d);
}

static inline int16_t selene_decode12_mod_q(uint16_t c) {
    int32_t diff = (int32_t)c - SELENE_Q;
    uint32_t mask = selene_sra31_u32(diff);
    return (int16_t)((int32_t)c - (int32_t)((uint32_t)SELENE_Q & ~mask));
}

/* =========================================================================
 * 4. Complete 7-Layer 288-Point NTT and InvNTT over Z_3457[X]/(X^288-X^144+1)
 * ========================================================================= */

static void ntt_half_inplace(int16_t *a, const int16_t r2[15], const int16_t r3[64][2]) {
    size_t idx2 = 0U;
    size_t idx3 = 0U;
    size_t layer, blk, j;

    for (layer = 0U; layer < 4U; layer++) {
        size_t n_blocks = (size_t)1U << (unsigned int)layer;
        size_t half = (size_t)72U >> (unsigned int)layer;
        size_t step = half << 1U;
        for (blk = 0U; blk < n_blocks; blk++) {
            size_t base = blk * step;
            int16_t w = r2[idx2++];
            for (j = 0U; j < half; j++) {
                int16_t u = a[base + j];
                int16_t v = selene_mul_mod_q(a[base + j + half], w);
                a[base + j] = selene_add_mod_q(u, v);
                a[base + j + half] = selene_sub_mod_q(u, v);
            }
        }
    }

    for (layer = 0U; layer < 2U; layer++) {
        size_t n_blocks3 = (layer == 0U) ? 16U : 48U;
        size_t third = (layer == 0U) ? 3U : 1U;
        size_t step3 = (layer == 0U) ? 9U : 3U;
        for (blk = 0U; blk < n_blocks3; blk++) {
            size_t base = blk * step3;
            int16_t r0 = r3[idx3][0];
            int16_t r0_sq = r3[idx3][1];
            idx3++;
            for (j = 0U; j < third; j++) {
                int16_t u0 = a[base + j];
                int16_t u1 = selene_mul_mod_q(a[base + j + third], r0);
                int16_t u2 = selene_mul_mod_q(a[base + j + 2U * third], r0_sq);
                int16_t d = selene_mul_mod_q(selene_sub_mod_q(u1, u2), SELENE_NTT_OMEGA3);
                a[base + j] = selene_add_mod_q(selene_add_mod_q(u0, u1), u2);
                a[base + j + third] = selene_add_mod_q(selene_sub_mod_q(u0, u2), d);
                a[base + j + 2U * third] = selene_sub_mod_q(selene_sub_mod_q(u0, u1), d);
            }
        }
    }
}

static void intt_half_inplace(int16_t *a, const int16_t r3[64][2], const int16_t r2[15]) {
    size_t idx3 = 0U;
    size_t idx2 = 0U;
    size_t layer, blk, j;

    for (layer = 0U; layer < 2U; layer++) {
        size_t n_blocks3 = (layer == 0U) ? 48U : 16U;
        size_t third = (layer == 0U) ? 1U : 3U;
        size_t step3 = (layer == 0U) ? 3U : 9U;
        for (blk = 0U; blk < n_blocks3; blk++) {
            size_t base = blk * step3;
            int16_t ir1 = r3[idx3][0];
            int16_t ir2 = r3[idx3][1];
            idx3++;
            for (j = 0U; j < third; j++) {
                int16_t y0 = a[base + j];
                int16_t y1 = a[base + j + third];
                int16_t y2 = a[base + j + 2U * third];
                int16_t d = selene_mul_mod_q(selene_sub_mod_q(y2, y1), SELENE_NTT_OMEGA3);
                a[base + j] = selene_mul_mod_q(selene_add_mod_q(selene_add_mod_q(y0, y1), y2), SELENE_NTT_INV3);
                a[base + j + third] = selene_mul_mod_q(selene_add_mod_q(selene_sub_mod_q(y0, y1), d), ir1);
                a[base + j + 2U * third] = selene_mul_mod_q(selene_sub_mod_q(selene_sub_mod_q(y0, y2), d), ir2);
            }
        }
    }

    for (layer = 0U; layer < 4U; layer++) {
        size_t n_blocks = (size_t)8U >> (unsigned int)layer;
        size_t half = (size_t)9U << (unsigned int)layer;
        size_t step = half << 1U;
        for (blk = 0U; blk < n_blocks; blk++) {
            size_t base = blk * step;
            int16_t iw = r2[idx2++];
            for (j = 0U; j < half; j++) {
                int16_t y0 = a[base + j];
                int16_t y1 = a[base + j + half];
                a[base + j] = selene_half_mod_q(selene_add_mod_q(y0, y1));
                a[base + j + half] = selene_mul_mod_q(selene_sub_mod_q(y0, y1), iw);
            }
        }
    }
}

void selene_ntt288_purec(int16_t dst[288], const int16_t src[288]) {
    size_t j;
    for (j = 0U; j < SELENE_HALF_N; j++) {
        int16_t fj = src[j];
        int16_t fjh = src[j + SELENE_HALF_N];
        int16_t t0 = selene_mul_mod_q(fjh, SELENE_NTT_OMEGA6);
        dst[j] = selene_add_mod_q(fj, t0);
        dst[j + SELENE_HALF_N] = selene_sub_mod_q(selene_add_mod_q(fj, fjh), t0);
    }
    ntt_half_inplace(&dst[0], selene_ntt_lo_r2, selene_ntt_lo_r3);
    ntt_half_inplace(&dst[SELENE_HALF_N], selene_ntt_hi_r2, selene_ntt_hi_r3);
}

void selene_intt288_purec(int16_t dst[288], const int16_t src[288]) {
    size_t j;
    if (dst != src) {
        memcpy(dst, src, SELENE_N * sizeof(int16_t));
    }
    intt_half_inplace(&dst[0], selene_intt_lo_r3, selene_intt_lo_r2);
    intt_half_inplace(&dst[SELENE_HALF_N], selene_intt_hi_r3, selene_intt_hi_r2);
    for (j = 0U; j < SELENE_HALF_N; j++) {
        int16_t lo = dst[j];
        int16_t hi = dst[j + SELENE_HALF_N];
        int16_t f1 = selene_mul_mod_q(selene_sub_mod_q(lo, hi), SELENE_NTT_INV_DIFF_OMEGA6);
        int16_t f0 = selene_sub_mod_q(lo, selene_mul_mod_q(f1, SELENE_NTT_OMEGA6));
        dst[j] = f0;
        dst[j + SELENE_HALF_N] = f1;
    }
}

void selene_poly_mul_acc_purec(int16_t acc[288], const int16_t a[288], const int16_t b[288]) {
    size_t i;
    for (i = 0U; i < SELENE_N; i++) {
        acc[i] = selene_add_mod_q(acc[i], selene_mul_mod_q(a[i], b[i]));
    }
}

void selene_poly_add_purec(int16_t dst[288], const int16_t b[288]) {
    size_t i;
    for (i = 0U; i < SELENE_N; i++) {
        dst[i] = selene_add_mod_q(dst[i], b[i]);
    }
}

void selene_cbd2_purec(int16_t dst[288], const uint8_t buf[144]) {
    size_t idx;
    for (idx = 0U; idx < SELENE_HALF_N; idx++) {
        uint32_t b = (uint32_t)buf[idx];
        int32_t a0 = (int32_t)((b & 1U) + ((b >> 1U) & 1U));
        int32_t b0 = (int32_t)(((b >> 2U) & 1U) + ((b >> 3U) & 1U));
        int32_t d0 = a0 - b0;
        int32_t a1 = (int32_t)(((b >> 4U) & 1U) + ((b >> 5U) & 1U));
        int32_t b1 = (int32_t)(((b >> 6U) & 1U) + ((b >> 7U) & 1U));
        int32_t d1 = a1 - b1;
        dst[2U * idx] = (int16_t)(d0 + (int32_t)((uint32_t)SELENE_Q & selene_sra31_u32(d0)));
        dst[2U * idx + 1U] = (int16_t)(d1 + (int32_t)((uint32_t)SELENE_Q & selene_sra31_u32(d1)));
    }
}

void selene_pack_poly12_purec(uint8_t dst[432], const int16_t poly[288]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_N; i += 2U) {
        uint32_t c0 = (uint32_t)(uint16_t)poly[i];
        uint32_t c1 = (uint32_t)(uint16_t)poly[i + 1U];
        dst[off] = (uint8_t)(c0 & 0xFFU);
        dst[off + 1U] = (uint8_t)(((c0 >> 8U) & 0x0FU) | ((c1 & 0x0FU) << 4U));
        dst[off + 2U] = (uint8_t)((c1 >> 4U) & 0xFFU);
        off += 3U;
    }
}

static void unpack_poly12_raw(uint16_t dst[288], const uint8_t src[432]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_N; i += 2U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        dst[i] = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
        dst[i + 1U] = (uint16_t)((b1 >> 4U) | (b2 << 4U));
        off += 3U;
    }
}

uint32_t selene_unpack_poly12_strict_purec(int16_t dst[288], const uint8_t src[432]) {
    uint32_t bad = 0U;
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_N; i += 2U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        uint16_t c0 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
        uint16_t c1 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
        bad |= selene_sra31_u32((SELENE_Q - 1) - (int32_t)c0);
        bad |= selene_sra31_u32((SELENE_Q - 1) - (int32_t)c1);
        dst[i] = (int16_t)c0;
        dst[i + 1U] = (int16_t)c1;
        off += 3U;
    }
    return bad;
}

static void pack_poly10(uint8_t dst[360], const uint16_t vals[288]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_N; i += 4U) {
        uint32_t c0 = (uint32_t)vals[i] & 0x3FFU;
        uint32_t c1 = (uint32_t)vals[i + 1U] & 0x3FFU;
        uint32_t c2 = (uint32_t)vals[i + 2U] & 0x3FFU;
        uint32_t c3 = (uint32_t)vals[i + 3U] & 0x3FFU;
        dst[off] = (uint8_t)(c0 & 0xFFU);
        dst[off + 1U] = (uint8_t)((c0 >> 8U) | ((c1 & 0x3FU) << 2U));
        dst[off + 2U] = (uint8_t)((c1 >> 6U) | ((c2 & 0x0FU) << 4U));
        dst[off + 3U] = (uint8_t)((c2 >> 4U) | ((c3 & 0x03U) << 6U));
        dst[off + 4U] = (uint8_t)(c3 >> 2U);
        off += 5U;
    }
}

static void unpack_poly10(uint16_t dst[288], const uint8_t src[360]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_N; i += 4U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        uint32_t b3 = (uint32_t)src[off + 3U];
        uint32_t b4 = (uint32_t)src[off + 4U];
        dst[i] = (uint16_t)((b0 | (b1 << 8U)) & 0x3FFU);
        dst[i + 1U] = (uint16_t)(((b1 >> 2U) | (b2 << 6U)) & 0x3FFU);
        dst[i + 2U] = (uint16_t)(((b2 >> 4U) | (b3 << 4U)) & 0x3FFU);
        dst[i + 3U] = (uint16_t)(((b3 >> 6U) | (b4 << 2U)) & 0x3FFU);
        off += 5U;
    }
}

static void pack_v3(uint8_t dst[99], const uint16_t vals[264]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 8U) {
        uint32_t acc = ((uint32_t)(vals[i] & 7U)) |
                       ((uint32_t)(vals[i + 1U] & 7U) << 3U) |
                       ((uint32_t)(vals[i + 2U] & 7U) << 6U) |
                       ((uint32_t)(vals[i + 3U] & 7U) << 9U) |
                       ((uint32_t)(vals[i + 4U] & 7U) << 12U) |
                       ((uint32_t)(vals[i + 5U] & 7U) << 15U) |
                       ((uint32_t)(vals[i + 6U] & 7U) << 18U) |
                       ((uint32_t)(vals[i + 7U] & 7U) << 21U);
        selene_store_le24(&dst[off], acc);
        off += 3U;
    }
}

static void unpack_v3(uint16_t dst[264], const uint8_t src[99]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 8U) {
        uint32_t acc = selene_load_le24(&src[off]);
        dst[i] = (uint16_t)(acc & 7U);
        dst[i + 1U] = (uint16_t)((acc >> 3U) & 7U);
        dst[i + 2U] = (uint16_t)((acc >> 6U) & 7U);
        dst[i + 3U] = (uint16_t)((acc >> 9U) & 7U);
        dst[i + 4U] = (uint16_t)((acc >> 12U) & 7U);
        dst[i + 5U] = (uint16_t)((acc >> 15U) & 7U);
        dst[i + 6U] = (uint16_t)((acc >> 18U) & 7U);
        dst[i + 7U] = (uint16_t)((acc >> 21U) & 7U);
        off += 3U;
    }
}

static void pack_v5(uint8_t dst[165], const uint16_t vals[264]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 8U) {
        uint64_t acc = ((uint64_t)(vals[i] & 0x1FU)) |
                       ((uint64_t)(vals[i + 1U] & 0x1FU) << 5U) |
                       ((uint64_t)(vals[i + 2U] & 0x1FU) << 10U) |
                       ((uint64_t)(vals[i + 3U] & 0x1FU) << 15U) |
                       ((uint64_t)(vals[i + 4U] & 0x1FU) << 20U) |
                       ((uint64_t)(vals[i + 5U] & 0x1FU) << 25U) |
                       ((uint64_t)(vals[i + 6U] & 0x1FU) << 30U) |
                       ((uint64_t)(vals[i + 7U] & 0x1FU) << 35U);
        dst[off] = (uint8_t)(acc & 0xFFULL);
        dst[off + 1U] = (uint8_t)((acc >> 8U) & 0xFFULL);
        dst[off + 2U] = (uint8_t)((acc >> 16U) & 0xFFULL);
        dst[off + 3U] = (uint8_t)((acc >> 24U) & 0xFFULL);
        dst[off + 4U] = (uint8_t)((acc >> 32U) & 0xFFULL);
        off += 5U;
    }
}

static void unpack_v5(uint16_t dst[264], const uint8_t src[165]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 8U) {
        uint64_t acc = ((uint64_t)src[off]) |
                       ((uint64_t)src[off + 1U] << 8U) |
                       ((uint64_t)src[off + 2U] << 16U) |
                       ((uint64_t)src[off + 3U] << 24U) |
                       ((uint64_t)src[off + 4U] << 32U);
        dst[i] = (uint16_t)(acc & 0x1FU);
        dst[i + 1U] = (uint16_t)((acc >> 5U) & 0x1FU);
        dst[i + 2U] = (uint16_t)((acc >> 10U) & 0x1FU);
        dst[i + 3U] = (uint16_t)((acc >> 15U) & 0x1FU);
        dst[i + 4U] = (uint16_t)((acc >> 20U) & 0x1FU);
        dst[i + 5U] = (uint16_t)((acc >> 25U) & 0x1FU);
        dst[i + 6U] = (uint16_t)((acc >> 30U) & 0x1FU);
        dst[i + 7U] = (uint16_t)((acc >> 35U) & 0x1FU);
        off += 5U;
    }
}

static void pack_v6(uint8_t dst[198], const uint16_t vals[264]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 4U) {
        uint32_t c0 = (uint32_t)vals[i] & 0x3FU;
        uint32_t c1 = (uint32_t)vals[i + 1U] & 0x3FU;
        uint32_t c2 = (uint32_t)vals[i + 2U] & 0x3FU;
        uint32_t c3 = (uint32_t)vals[i + 3U] & 0x3FU;
        dst[off] = (uint8_t)(c0 | ((c1 & 0x03U) << 6U));
        dst[off + 1U] = (uint8_t)((c1 >> 2U) | ((c2 & 0x0FU) << 4U));
        dst[off + 2U] = (uint8_t)((c2 >> 4U) | (c3 << 2U));
        off += 3U;
    }
}

static void unpack_v6(uint16_t dst[264], const uint8_t src[198]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < SELENE_V_COEFFS; i += 4U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        dst[i] = (uint16_t)(b0 & 0x3FU);
        dst[i + 1U] = (uint16_t)(((b0 >> 6U) | (b1 << 2U)) & 0x3FU);
        dst[i + 2U] = (uint16_t)(((b1 >> 4U) | (b2 << 4U)) & 0x3FU);
        dst[i + 3U] = (uint16_t)((b2 >> 2U) & 0x3FU);
        off += 3U;
    }
}

/* =========================================================================
 * 5. Pure-Integer Constant-Time Leech Lattice (M_24 / Lambda_24) Encoder & CVP
 * ========================================================================= */

static inline int32_t ct_select_i32(int32_t v0, int32_t v1, int32_t sel) {
    uint32_t mask = selene_ct_barrier_u32(0U - ((uint32_t)sel & 1U));
    return (int32_t)(((uint32_t)v0 & ~mask) | ((uint32_t)v1 & mask));
}

static inline uint32_t ct_lt_mask_u32(int32_t a, int32_t b) {
    return selene_ct_barrier_u32(selene_sra31_u32(a - b));
}

static inline int32_t clamp_inf_i32(int32_t x) {
    uint32_t mask = ct_lt_mask_u32(SELENE_INF_I32, x);
    return (int32_t)(((uint32_t)x & ~mask) | ((uint32_t)SELENE_INF_I32 & mask));
}

static inline int32_t ct_eq_mask_i32(int32_t a, int32_t b) {
    uint32_t diff = (uint32_t)a ^ (uint32_t)b;
    uint32_t is_eq = 1U ^ ((diff | selene_ct_barrier_u32(0U - diff)) >> 31U);
    return (int32_t)(0U - is_eq);
}

static SELENE_NOINLINE_NOCLONE void leech_encode_block_body(uint16_t out[24], uint32_t msg24) {
    uint32_t y[24];
    unsigned int shift = 0U;
    size_t r, j;

    memset(y, 0, sizeof(y));
    for (r = 0U; r < 19U; r++) {
        const selene_m24_row_t *row = &selene_m24_hnf_mod4[r];
        unsigned int nbits = (unsigned int)row->nbits;
        uint32_t mask = (1U << nbits) - 1U;
        uint32_t coeff = (msg24 >> shift) & mask;
        shift += nbits;
        for (j = (size_t)row->row_idx; j < 24U; j++) {
            y[j] = (y[j] + coeff * (uint32_t)row->entries[j]) & 3U;
        }
    }
    for (j = 0U; j < 24U; j++) {
        out[j] = (uint16_t)((y[j] * (uint32_t)SELENE_Q + 2U) >> 2U);
    }
    selene_secure_wipe(y, sizeof(y));
    selene_secure_wipe(&msg24, sizeof(msg24));
}

void selene_leech_encode_block(uint16_t out[24], uint32_t msg24) {
    if (out == NULL) {
        selene_secure_wipe(&msg24, sizeof(msg24));
        return;
    }
    leech_encode_block_body(out, msg24);
    selene_secure_wipe(&msg24, sizeof(msg24));
    selene_wipe_kernel_stack();
    selene_clobber_scratch_regs();
}

void selene_leech_cvp24_core_purec(const uint16_t w[24], int32_t cvp_work[512]) {
    int32_t *q0_m0 = &cvp_work[0];
    int32_t *q0_m1 = &cvp_work[24];
    int32_t *q1_m0 = &cvp_work[48];
    int32_t *q1_m1 = &cvp_work[72];
    int32_t *s0_m0 = &cvp_work[96];
    int32_t *s0_m1 = &cvp_work[120];
    int32_t *s1_m0 = &cvp_work[144];
    int32_t *s1_m1 = &cvp_work[168];
    int32_t *t_vec = &cvp_work[196];
    int32_t *d0    = &cvp_work[220];
    int32_t *d1    = &cvp_work[244];
    int32_t *del0  = &cvp_work[268];
    int32_t *del1  = &cvp_work[292];
    int32_t *col_cost = &cvp_work[316];
    int32_t *col_zpar = &cvp_work[412];

    int32_t col_mindel[6][16];
    int32_t col_minidx[6][16];
    uint64_t best_key = ((uint64_t)(uint32_t)SELENE_INF_I32 << 9U) | 999ULL;
    int32_t best_m = 0;
    int32_t best_cw = 0;
    int32_t best_flip = -1;
    size_t k, i, j, pat, r, h_idx, dst_st;
    int32_t m, p_col;

    /* 1. Half-Hadamard target lift T_(2k) = 4*(w_(2k)+w_(2k+1)), T_(2k+1) = 4*(w_(2k)-w_(2k+1)). */
    for (k = 0U; k < 12U; k++) {
        int32_t a = (int32_t)w[2U * k];
        int32_t b = (int32_t)w[2U * k + 1U];
        t_vec[2U * k] = (int32_t)((uint32_t)(a + b) << 2U);
        t_vec[2U * k + 1U] = (int32_t)((uint32_t)(a - b) << 2U);
    }

    for (m = 0; m < 2; m++) {
        int32_t *q0 = (m == 0) ? q0_m0 : q0_m1;
        int32_t *q1 = (m == 0) ? q1_m0 : q1_m1;
        int32_t *s0 = (m == 0) ? s0_m0 : s0_m1;
        int32_t *s1 = (m == 0) ? s1_m0 : s1_m1;
        int32_t mq = m * SELENE_Q;

        /* Step 1: Normative 0-DIV int32 SplitRank reciprocal & branchless z-flip delta. */
        for (i = 0U; i < 24U; i++) {
            int32_t ti = t_vec[i] - mq;

            /* b == 0 */
            int32_t prod0 = (int32_t)((uint32_t)(ti + SELENE_TWO_Q) * 38825U + 3564U);
            int32_t qi0 = selene_asr32(prod0, 29U);
            int32_t diff0 = ti - (int32_t)((uint32_t)qi0 << 2U) * SELENE_Q;
            int32_t di0 = (int32_t)((uint32_t)diff0 * (uint32_t)diff0);
            int32_t si0 = (int32_t)(1U | selene_sra31_u32(diff0));
            int32_t diff0_flip = diff0 - si0 * SELENE_FOUR_Q;

            /* b == 1 */
            int32_t num1 = ti - SELENE_TWO_Q;
            int32_t prod1 = (int32_t)((uint32_t)(num1 + SELENE_TWO_Q) * 38825U + 3564U);
            int32_t qi1 = selene_asr32(prod1, 29U);
            int32_t diff1 = ti - (2 + (int32_t)((uint32_t)qi1 << 2U)) * SELENE_Q;
            int32_t di1 = (int32_t)((uint32_t)diff1 * (uint32_t)diff1);
            int32_t si1 = (int32_t)(1U | selene_sra31_u32(diff1));
            int32_t diff1_flip = diff1 - si1 * SELENE_FOUR_Q;

            d0[i] = di0;
            del0[i] = (int32_t)((uint32_t)diff0_flip * (uint32_t)diff0_flip) - di0;
            q0[i] = qi0;
            s0[i] = si0;

            d1[i] = di1;
            del1[i] = (int32_t)((uint32_t)diff1_flip * (uint32_t)diff1_flip) - di1;
            q1[i] = qi1;
            s1[i] = si1;
        }

        /* Step 2: Intra-column scan across j = 0..5 and 4-bit pattern pat = 0..15. */
        for (j = 0U; j < 6U; j++) {
            size_t base = 4U * j;
            for (pat = 0U; pat < 16U; pat++) {
                int32_t c_sum = 0;
                int32_t zp = 0;
                int32_t md = SELENE_INF_I32;
                int32_t mi = 0;
                for (r = 0U; r < 4U; r++) {
                    size_t idx = base + r;
                    int32_t bit = (int32_t)((pat >> (unsigned int)r) & 1U);
                    int32_t di = ct_select_i32(d0[idx], d1[idx], bit);
                    int32_t deli = ct_select_i32(del0[idx], del1[idx], bit);
                    int32_t qi = ct_select_i32(q0[idx], q1[idx], bit);
                    uint32_t take = ct_lt_mask_u32(deli, md);
                    c_sum += di;
                    zp = (int32_t)((uint32_t)zp ^ ((uint32_t)qi & 1U));
                    md = (int32_t)(((uint32_t)md & ~take) | ((uint32_t)deli & take));
                    mi = (int32_t)(((uint32_t)mi & ~take) | ((uint32_t)r & take));
                }
                col_cost[j * 16U + pat] = c_sum;
                col_zpar[j * 16U + pat] = zp;
                col_mindel[j][pat] = md;
                col_minidx[j][pat] = mi;
            }
        }

        /* Step 3: Pull-schedule 4-state Hexacode DP across p_col in {0, 1} and 64 H_6 codewords. */
        for (p_col = 0; p_col < 2; p_col++) {
            for (h_idx = 0U; h_idx < 64U; h_idx++) {
                const uint8_t *h = selene_h6_codewords[h_idx];
                int32_t dp0[4] = {0, SELENE_INF_I32, SELENE_INF_I32, SELENE_INF_I32};
                int32_t dp1[4] = {SELENE_INF_I32, SELENE_INF_I32, SELENE_INF_I32, SELENE_INF_I32};
                int32_t cw0[4] = {0, 0, 0, 0};
                int32_t cw1[4] = {0, 0, 0, 0};
                int32_t fl1[4] = {-1, -1, -1, -1};

                for (j = 0U; j < 6U; j++) {
                    size_t pat0 = (size_t)selene_mog_cols[h[j]][p_col][0];
                    size_t pat1 = (size_t)selene_mog_cols[h[j]][p_col][1];
                    int32_t c_a = col_cost[j * 16U + pat0];
                    int32_t z_a = col_zpar[j * 16U + pat0];
                    int32_t md_a = col_mindel[j][pat0];
                    int32_t mi_a = (int32_t)(4U * j) + col_minidx[j][pat0];

                    int32_t c_b = col_cost[j * 16U + pat1];
                    int32_t z_b = col_zpar[j * 16U + pat1];
                    int32_t md_b = col_mindel[j][pat1];
                    int32_t mi_b = (int32_t)(4U * j) + col_minidx[j][pat1];

                    unsigned int sh = (unsigned int)(4U * j);
                    int32_t pat0_sh = (int32_t)((uint32_t)pat0 << sh);
                    int32_t pat1_sh = (int32_t)((uint32_t)pat1 << sh);

                    int32_t ndp0[4], ndp1[4], ncw0[4], ncw1[4], nfl1[4];

                    for (dst_st = 0U; dst_st < 4U; dst_st++) {
                        size_t tp = dst_st >> 1U;
                        int32_t zp = (int32_t)(dst_st & 1U);
                        size_t base_a = tp << 1U;
                        size_t base_b = (tp ^ 1U) << 1U;
                        int32_t sel_a = (int32_t)((uint32_t)zp ^ (uint32_t)z_a);
                        int32_t sel_b = (int32_t)((uint32_t)zp ^ (uint32_t)z_b);

                        int32_t dp0_a0 = ct_select_i32(dp0[base_a], dp0[base_a + 1U], sel_a);
                        int32_t dp0_af = ct_select_i32(dp0[base_a + 1U], dp0[base_a], sel_a);
                        int32_t cw0_a0 = ct_select_i32(cw0[base_a], cw0[base_a + 1U], sel_a);
                        int32_t cw0_af = ct_select_i32(cw0[base_a + 1U], cw0[base_a], sel_a);
                        int32_t dp1_a0 = ct_select_i32(dp1[base_a], dp1[base_a + 1U], sel_a);
                        int32_t cw1_a0 = ct_select_i32(cw1[base_a], cw1[base_a + 1U], sel_a);
                        int32_t fl1_a0 = ct_select_i32(fl1[base_a], fl1[base_a + 1U], sel_a);

                        int32_t dp0_b0 = ct_select_i32(dp0[base_b], dp0[base_b + 1U], sel_b);
                        int32_t dp0_bf = ct_select_i32(dp0[base_b + 1U], dp0[base_b], sel_b);
                        int32_t cw0_b0 = ct_select_i32(cw0[base_b], cw0[base_b + 1U], sel_b);
                        int32_t cw0_bf = ct_select_i32(cw0[base_b + 1U], cw0[base_b], sel_b);
                        int32_t dp1_b0 = ct_select_i32(dp1[base_b], dp1[base_b + 1U], sel_b);
                        int32_t cw1_b0 = ct_select_i32(cw1[base_b], cw1[base_b + 1U], sel_b);
                        int32_t fl1_b0 = ct_select_i32(fl1[base_b], fl1[base_b + 1U], sel_b);

                        int32_t va = clamp_inf_i32(dp0_a0 + c_a);
                        int32_t vb = clamp_inf_i32(dp0_b0 + c_b);
                        uint32_t take_b = ct_lt_mask_u32(vb, va);

                        int32_t best_u = clamp_inf_i32(dp1_a0 + c_a);
                        int32_t best_w = (int32_t)((uint32_t)cw1_a0 | (uint32_t)pat0_sh);
                        int32_t best_f = fl1_a0;

                        int32_t u1 = clamp_inf_i32(dp0_af + c_a + md_a);
                        int32_t w1 = (int32_t)((uint32_t)cw0_af | (uint32_t)pat0_sh);
                        uint32_t m1 = ct_lt_mask_u32(u1, best_u);

                        int32_t u2 = clamp_inf_i32(dp1_b0 + c_b);
                        int32_t w2 = (int32_t)((uint32_t)cw1_b0 | (uint32_t)pat1_sh);
                        uint32_t m2;

                        int32_t u3 = clamp_inf_i32(dp0_bf + c_b + md_b);
                        int32_t w3 = (int32_t)((uint32_t)cw0_bf | (uint32_t)pat1_sh);
                        uint32_t m3;

                        ndp0[dst_st] = (int32_t)(((uint32_t)va & ~take_b) | ((uint32_t)vb & take_b));
                        ncw0[dst_st] = (int32_t)((((uint32_t)cw0_a0 | (uint32_t)pat0_sh) & ~take_b) |
                                                 (((uint32_t)cw0_b0 | (uint32_t)pat1_sh) & take_b));

                        best_u = (int32_t)(((uint32_t)best_u & ~m1) | ((uint32_t)u1 & m1));
                        best_w = (int32_t)(((uint32_t)best_w & ~m1) | ((uint32_t)w1 & m1));
                        best_f = (int32_t)(((uint32_t)best_f & ~m1) | ((uint32_t)mi_a & m1));

                        m2 = ct_lt_mask_u32(u2, best_u);
                        best_u = (int32_t)(((uint32_t)best_u & ~m2) | ((uint32_t)u2 & m2));
                        best_w = (int32_t)(((uint32_t)best_w & ~m2) | ((uint32_t)w2 & m2));
                        best_f = (int32_t)(((uint32_t)best_f & ~m2) | ((uint32_t)fl1_b0 & m2));

                        m3 = ct_lt_mask_u32(u3, best_u);
                        best_u = (int32_t)(((uint32_t)best_u & ~m3) | ((uint32_t)u3 & m3));
                        best_w = (int32_t)(((uint32_t)best_w & ~m3) | ((uint32_t)w3 & m3));
                        best_f = (int32_t)(((uint32_t)best_f & ~m3) | ((uint32_t)mi_b & m3));

                        ndp1[dst_st] = best_u;
                        ncw1[dst_st] = best_w;
                        nfl1[dst_st] = best_f;
                    }

                    for (dst_st = 0U; dst_st < 4U; dst_st++) {
                        dp0[dst_st] = ndp0[dst_st];
                        dp1[dst_st] = ndp1[dst_st];
                        cw0[dst_st] = ncw0[dst_st];
                        cw1[dst_st] = ncw1[dst_st];
                        fl1[dst_st] = nfl1[dst_st];
                    }
                }

                {
                    size_t final_st = ((size_t)p_col << 1U) | (size_t)m;
                    uint64_t cid_base = (uint64_t)(((uint32_t)m << 8U) |
                                                   ((uint32_t)p_col << 7U) |
                                                   ((uint32_t)h_idx << 1U));
                    uint64_t key0 = ((uint64_t)(uint32_t)dp0[final_st] << 9U) | cid_base;
                    uint64_t mask0_u64 = selene_ct_mask_u64((uint32_t)selene_ct_lt64(key0, best_key));
                    uint32_t mask0 = (uint32_t)mask0_u64;
                    uint64_t key1;
                    uint64_t mask1_u64;
                    uint32_t mask1;

                    best_key = (best_key & ~mask0_u64) | (key0 & mask0_u64);
                    best_m = (int32_t)(((uint32_t)best_m & ~mask0) | ((uint32_t)m & mask0));
                    best_cw = (int32_t)(((uint32_t)best_cw & ~mask0) | ((uint32_t)cw0[final_st] & mask0));
                    best_flip = (int32_t)(((uint32_t)best_flip & ~mask0) | (0xFFFFFFFFU & mask0));

                    key1 = ((uint64_t)(uint32_t)dp1[final_st] << 9U) | (cid_base | 1ULL);
                    mask1_u64 = selene_ct_mask_u64((uint32_t)selene_ct_lt64(key1, best_key));
                    mask1 = (uint32_t)mask1_u64;

                    best_key = (best_key & ~mask1_u64) | (key1 & mask1_u64);
                    best_m = (int32_t)(((uint32_t)best_m & ~mask1) | ((uint32_t)m & mask1));
                    best_cw = (int32_t)(((uint32_t)best_cw & ~mask1) | ((uint32_t)cw1[final_st] & mask1));
                    best_flip = (int32_t)(((uint32_t)best_flip & ~mask1) | ((uint32_t)fl1[final_st] & mask1));
                }
            }
        }
    }

    cvp_work[192] = best_m;
    cvp_work[193] = best_cw;
    cvp_work[194] = best_flip;
    cvp_work[195] = (int32_t)(uint32_t)(best_key >> 9U);

    selene_secure_wipe(&cvp_work[196], (512U - 196U) * sizeof(int32_t));
    selene_secure_wipe(col_mindel, sizeof(col_mindel));
    selene_secure_wipe(col_minidx, sizeof(col_minidx));
}

static uint32_t leech_reconstruct_msg24(
    const int32_t cvp_work[512], int32_t best_x[24], int32_t y_vec[24]) {
    const int32_t *q0_m0 = &cvp_work[0];
    const int32_t *q0_m1 = &cvp_work[24];
    const int32_t *q1_m0 = &cvp_work[48];
    const int32_t *q1_m1 = &cvp_work[72];
    const int32_t *s0_m0 = &cvp_work[96];
    const int32_t *s0_m1 = &cvp_work[120];
    const int32_t *s1_m0 = &cvp_work[144];
    const int32_t *s1_m1 = &cvp_work[168];
    int32_t best_m = cvp_work[192];
    int32_t best_cw = cvp_work[193];
    int32_t best_flip = cvp_work[194];
    uint32_t msg24 = 0U;
    unsigned int shift = 0U;
    size_t i, k, r, j;

    for (i = 0U; i < 24U; i++) {
        int32_t bit = (int32_t)(((uint32_t)best_cw >> (unsigned int)i) & 1U);
        int32_t qm0 = ct_select_i32(q0_m0[i], q0_m1[i], best_m);
        int32_t qm1 = ct_select_i32(q1_m0[i], q1_m1[i], best_m);
        int32_t sm0 = ct_select_i32(s0_m0[i], s0_m1[i], best_m);
        int32_t sm1 = ct_select_i32(s1_m0[i], s1_m1[i], best_m);
        int32_t qi = ct_select_i32(qm0, qm1, bit);
        int32_t si = ct_select_i32(sm0, sm1, bit);
        qi += (int32_t)((uint32_t)si & (uint32_t)ct_eq_mask_i32((int32_t)i, best_flip));
        best_x[i] = best_m + (int32_t)((uint32_t)bit << 1U) + (int32_t)((uint32_t)qi << 2U);
    }

    for (k = 0U; k < 12U; k++) {
        int32_t a = best_x[2U * k];
        int32_t b = best_x[2U * k + 1U];
        y_vec[2U * k] = (int32_t)(((uint32_t)(a + b) >> 1U) & 3U);
        y_vec[2U * k + 1U] = (int32_t)(((uint32_t)(a - b) >> 1U) & 3U);
    }

    for (r = 0U; r < 19U; r++) {
        const selene_m24_row_t *row = &selene_m24_hnf_mod4[r];
        unsigned int nbits = (unsigned int)row->nbits;
        size_t r_idx = (size_t)row->row_idx;
        uint32_t coeff = ((uint32_t)y_vec[r_idx] >> (2U - nbits)) & ((1U << nbits) - 1U);
        msg24 |= (coeff << shift);
        shift += nbits;
        for (j = r_idx; j < 24U; j++) {
            y_vec[j] = (int32_t)(((uint32_t)y_vec[j] - coeff * (uint32_t)row->entries[j]) & 3U);
        }
    }

    return msg24;
}

static uint32_t leech_decode_block_with_work(
    const uint16_t w[24], int32_t cvp_work[512], int32_t best_x[24], int32_t y_vec[24]) {
    uint32_t msg24;
    selene_dispatch_leech_cvp24_core(w, cvp_work);
    msg24 = leech_reconstruct_msg24(cvp_work, best_x, y_vec);
    selene_secure_wipe(cvp_work, 196U * sizeof(int32_t));
    selene_secure_wipe(best_x, 24U * sizeof(int32_t));
    selene_secure_wipe(y_vec, 24U * sizeof(int32_t));
    return msg24;
}

static SELENE_NOINLINE_NOCLONE uint32_t leech_decode_block_body(const uint16_t w[24]) {
    SELENE_ALIGN64 int32_t cvp_work[512];
    int32_t best_x[24];
    int32_t y_vec[24];
    uint16_t w_canon[24];
    uint32_t msg24;
    size_t i;

    for (i = 0U; i < 24U; i++) {
        w_canon[i] = (uint16_t)selene_barrett_reduce_q((int32_t)w[i]);
    }
    memset(cvp_work, 0, sizeof(cvp_work));
    msg24 = leech_decode_block_with_work(w_canon, cvp_work, best_x, y_vec);
    selene_secure_wipe(w_canon, sizeof(w_canon));
    selene_secure_wipe(cvp_work, sizeof(cvp_work));
    selene_secure_wipe(best_x, sizeof(best_x));
    selene_secure_wipe(y_vec, sizeof(y_vec));
    return msg24;
}

uint32_t selene_leech_decode_block(const uint16_t w[24]) {
    uint32_t res;
    if (w == NULL) {
        return 0U;
    }
    res = leech_decode_block_body(w);
    selene_wipe_kernel_stack();
    selene_clobber_scratch_regs_keep_retval();
    return res;
}

/* =========================================================================
 * 6. Unified 7-Oracle SHAKE256 Schedule & Batched Matrix/CBD Samplers
 * ========================================================================= */

typedef struct {
    uint8_t id;
    size_t k;
    unsigned int du;
    unsigned int dv;
    size_t u_poly_bytes;
    size_t u_bytes;
    size_t pk_bytes;
    size_t ct_bytes;
} selene_suite_params_t;

static const selene_suite_params_t g_params_selene1 = {
    1U, SELENE1_K, SELENE1_DU, SELENE1_DV,
    SELENE1_U_POLY_BYTES, SELENE1_U_BYTES,
    SELENE1_PUBLIC_KEY_SIZE, SELENE1_CIPHERTEXT_SIZE
};

static const selene_suite_params_t g_params_selene3 = {
    3U, SELENE3_K, SELENE3_DU, SELENE3_DV,
    SELENE3_U_POLY_BYTES, SELENE3_U_BYTES,
    SELENE3_PUBLIC_KEY_SIZE, SELENE3_CIPHERTEXT_SIZE
};

static const selene_suite_params_t g_params_selene5 = {
    5U, SELENE5_K, SELENE5_DU, SELENE5_DV,
    SELENE5_U_POLY_BYTES, SELENE5_U_BYTES,
    SELENE5_PUBLIC_KEY_SIZE, SELENE5_CIPHERTEXT_SIZE
};

static const uint8_t k_dom_g[11]   = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'G'};
static const uint8_t k_dom_mat[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'M', 'A', 'T'};
static const uint8_t k_dom_cbd[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'C', 'B', 'D'};
static const uint8_t k_dom_pk[12]  = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'P', 'K'};
static const uint8_t k_dom_h[11]   = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'H'};
static const uint8_t k_dom_kdf[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'K', 'D', 'F'};
static const uint8_t k_dom_rej[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'R', 'E', 'J'};

static void oracle_g(uint8_t dst[64], uint8_t param_id, const uint8_t d[32], selene_shake256_ctx *xof) {
    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_g, sizeof(k_dom_g));
    selene_shake256_absorb(xof, &param_id, 1U);
    selene_shake256_absorb(xof, d, 32U);
    selene_shake256_squeeze(xof, dst, 64U);
    selene_secure_wipe(xof, sizeof(*xof));
}

static void oracle_pk(
    uint8_t dst[32], uint8_t param_id, const uint8_t *pk, size_t pk_bytes, selene_shake256_ctx *xof) {
    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_pk, sizeof(k_dom_pk));
    selene_shake256_absorb(xof, &param_id, 1U);
    selene_shake256_absorb(xof, pk, pk_bytes);
    selene_shake256_squeeze(xof, dst, 32U);
    selene_secure_wipe(xof, sizeof(*xof));
}

static void oracle_h(
    uint8_t dst[64], uint8_t param_id, const uint8_t m[33], const uint8_t h_pk[32], selene_shake256_ctx *xof) {
    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_h, sizeof(k_dom_h));
    selene_shake256_absorb(xof, &param_id, 1U);
    selene_shake256_absorb(xof, m, SELENE_MESSAGE_SIZE);
    selene_shake256_absorb(xof, h_pk, 32U);
    selene_shake256_squeeze(xof, dst, 64U);
    selene_secure_wipe(xof, sizeof(*xof));
}

static void oracle_kdf(
    uint8_t dst[32], uint8_t param_id, const uint8_t k_bar[32],
    const uint8_t *ct, size_t ct_bytes, selene_shake256_ctx *xof) {
    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_kdf, sizeof(k_dom_kdf));
    selene_shake256_absorb(xof, &param_id, 1U);
    selene_shake256_absorb(xof, k_bar, 32U);
    selene_shake256_absorb(xof, ct, ct_bytes);
    selene_shake256_squeeze(xof, dst, 32U);
    selene_secure_wipe(xof, sizeof(*xof));
}

static void oracle_rej(
    uint8_t dst[32], uint8_t param_id, const uint8_t z[32],
    const uint8_t *ct, size_t ct_bytes, selene_shake256_ctx *xof) {
    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_rej, sizeof(k_dom_rej));
    selene_shake256_absorb(xof, &param_id, 1U);
    selene_shake256_absorb(xof, z, 32U);
    selene_shake256_absorb(xof, ct, ct_bytes);
    selene_shake256_squeeze(xof, dst, 32U);
    selene_secure_wipe(xof, sizeof(*xof));
}

/* Single-lane SampleNTT for a_t[row_r][col_c] = SampleNTT(rho, col_c, row_r, param_id)
 * absorbing "SELENE-v1-MAT" || param_id || row_r || col_c || rho[32]. */
static void sample_ntt_single(
    int16_t dst[288], const uint8_t rho[32],
    uint8_t row_r, uint8_t col_c, uint8_t param_id,
    selene_shake256_ctx *xof) {
    uint8_t hdr[3];
    uint8_t stream[138];
    uint8_t rem[2] = {0U, 0U};
    size_t rem_len = 0U;
    size_t cnt = 0U;

    hdr[0] = param_id;
    hdr[1] = row_r;
    hdr[2] = col_c;

    selene_shake256_init(xof);
    selene_shake256_absorb(xof, k_dom_mat, sizeof(k_dom_mat));
    selene_shake256_absorb(xof, hdr, sizeof(hdr));
    selene_shake256_absorb(xof, rho, 32U);
    selene_shake256_finalize(xof);

    while (cnt < SELENE_N) {
        size_t total = rem_len + SELENE_SHAKE256_RATE;
        size_t pos = 0U;
        size_t r_idx;
        for (r_idx = 0U; r_idx < rem_len; r_idx++) {
            stream[r_idx] = rem[r_idx];
        }
        selene_shake256_squeeze(xof, &stream[rem_len], SELENE_SHAKE256_RATE);
        for (; pos + 3U <= total && cnt < SELENE_N; pos += 3U) {
            uint32_t b0 = (uint32_t)stream[pos];
            uint32_t b1 = (uint32_t)stream[pos + 1U];
            uint32_t b2 = (uint32_t)stream[pos + 2U];
            uint16_t d1 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
            uint16_t d2 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
            if (d1 < SELENE_Q) {
                dst[cnt++] = (int16_t)d1;
            }
            if (d2 < SELENE_Q && cnt < SELENE_N) {
                dst[cnt++] = (int16_t)d2;
            }
        }
        if (cnt < SELENE_N) {
            rem_len = total - pos;
            for (r_idx = 0U; r_idx < rem_len; r_idx++) {
                rem[r_idx] = stream[pos + r_idx];
            }
        } else {
            rem_len = 0U;
        }
    }
    selene_secure_wipe(xof, sizeof(*xof));
}

/* 4-way batched SampleNTT using selene_dispatch_keccak_f1600_x4. */
static void sample_ntt_x4(
    int16_t *dsts[4], const uint8_t rho[32],
    const uint8_t rows_r[4], const uint8_t cols_c[4], uint8_t param_id,
    uint64_t states[25][4]) {
    uint8_t blk[SELENE_SHAKE256_RATE];
    uint8_t stream[138];
    uint8_t rem[4][2];
    size_t rem_len[4] = {0U, 0U, 0U, 0U};
    size_t cnt[4] = {0U, 0U, 0U, 0U};
    size_t p, w;

    memset(states, 0, (size_t)25U * 4U * sizeof(uint64_t));
    memset(rem, 0, sizeof(rem));

    for (p = 0U; p < 4U; p++) {
        memset(blk, 0, sizeof(blk));
        memcpy(&blk[0], k_dom_mat, sizeof(k_dom_mat));
        blk[13] = param_id;
        blk[14] = rows_r[p];
        blk[15] = cols_c[p];
        memcpy(&blk[16], rho, 32U);
        blk[48] = 0x1FU;
        blk[SELENE_SHAKE256_RATE - 1U] = 0x80U;
        for (w = 0U; w < 17U; w++) {
            states[w][p] = selene_load_le64(&blk[w * 8U]);
        }
    }

    while (cnt[0] < SELENE_N || cnt[1] < SELENE_N || cnt[2] < SELENE_N || cnt[3] < SELENE_N) {
        selene_dispatch_keccak_f1600_x4(states);
        for (p = 0U; p < 4U; p++) {
            if (cnt[p] >= SELENE_N) {
                continue;
            }
            {
                size_t total = rem_len[p] + SELENE_SHAKE256_RATE;
                size_t pos = 0U;
                size_t r_idx;
                for (r_idx = 0U; r_idx < rem_len[p]; r_idx++) {
                    stream[r_idx] = rem[p][r_idx];
                }
                for (w = 0U; w < 17U; w++) {
                    selene_store_le64(&stream[rem_len[p] + w * 8U], states[w][p]);
                }
                for (; pos + 3U <= total && cnt[p] < SELENE_N; pos += 3U) {
                    uint32_t b0 = (uint32_t)stream[pos];
                    uint32_t b1 = (uint32_t)stream[pos + 1U];
                    uint32_t b2 = (uint32_t)stream[pos + 2U];
                    uint16_t d1 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
                    uint16_t d2 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
                    if (d1 < SELENE_Q) {
                        dsts[p][cnt[p]++] = (int16_t)d1;
                    }
                    if (d2 < SELENE_Q && cnt[p] < SELENE_N) {
                        dsts[p][cnt[p]++] = (int16_t)d2;
                    }
                }
                if (cnt[p] < SELENE_N) {
                    rem_len[p] = total - pos;
                    for (r_idx = 0U; r_idx < rem_len[p]; r_idx++) {
                        rem[p][r_idx] = stream[pos + r_idx];
                    }
                } else {
                    rem_len[p] = 0U;
                }
            }
        }
    }
    selene_secure_wipe(states, (size_t)25U * 4U * sizeof(uint64_t));
}

/* 2-way batched SampleNTT using selene_dispatch_keccak_f1600_x2. */
static void sample_ntt_x2(
    int16_t *dsts[2], const uint8_t rho[32],
    const uint8_t rows_r[2], const uint8_t cols_c[2], uint8_t param_id) {
    SELENE_ALIGN64 uint64_t states[25][2];
    uint8_t blk[SELENE_SHAKE256_RATE];
    uint8_t stream[138];
    uint8_t rem[2][2];
    size_t rem_len[2] = {0U, 0U};
    size_t cnt[2] = {0U, 0U};
    size_t p, w;

    memset(states, 0, sizeof(states));
    memset(rem, 0, sizeof(rem));

    for (p = 0U; p < 2U; p++) {
        memset(blk, 0, sizeof(blk));
        memcpy(&blk[0], k_dom_mat, sizeof(k_dom_mat));
        blk[13] = param_id;
        blk[14] = rows_r[p];
        blk[15] = cols_c[p];
        memcpy(&blk[16], rho, 32U);
        blk[48] = 0x1FU;
        blk[SELENE_SHAKE256_RATE - 1U] = 0x80U;
        for (w = 0U; w < 17U; w++) {
            states[w][p] = selene_load_le64(&blk[w * 8U]);
        }
    }

    while (cnt[0] < SELENE_N || cnt[1] < SELENE_N) {
        selene_dispatch_keccak_f1600_x2(states);
        for (p = 0U; p < 2U; p++) {
            if (cnt[p] >= SELENE_N) {
                continue;
            }
            {
                size_t total = rem_len[p] + SELENE_SHAKE256_RATE;
                size_t pos = 0U;
                size_t r_idx;
                for (r_idx = 0U; r_idx < rem_len[p]; r_idx++) {
                    stream[r_idx] = rem[p][r_idx];
                }
                for (w = 0U; w < 17U; w++) {
                    selene_store_le64(&stream[rem_len[p] + w * 8U], states[w][p]);
                }
                for (; pos + 3U <= total && cnt[p] < SELENE_N; pos += 3U) {
                    uint32_t b0 = (uint32_t)stream[pos];
                    uint32_t b1 = (uint32_t)stream[pos + 1U];
                    uint32_t b2 = (uint32_t)stream[pos + 2U];
                    uint16_t d1 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
                    uint16_t d2 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
                    if (d1 < SELENE_Q) {
                        dsts[p][cnt[p]++] = (int16_t)d1;
                    }
                    if (d2 < SELENE_Q && cnt[p] < SELENE_N) {
                        dsts[p][cnt[p]++] = (int16_t)d2;
                    }
                }
                if (cnt[p] < SELENE_N) {
                    rem_len[p] = total - pos;
                    for (r_idx = 0U; r_idx < rem_len[p]; r_idx++) {
                        rem[p][r_idx] = stream[pos + r_idx];
                    }
                } else {
                    rem_len[p] = 0U;
                }
            }
        }
    }
    selene_secure_wipe(states, sizeof(states));
}

static void expand_at(
    int16_t a_t[][SELENE5_K][SELENE_N],
    const uint8_t rho[32],
    size_t k,
    uint8_t param_id,
    selene_scratch_t *sc) {
    int16_t *targets[16];
    uint8_t rows_r[16];
    uint8_t cols_c[16];
    size_t n_pairs = 0U;
    size_t r, c, idx = 0U;
    selene_tier_t tier = selene_active_tier();

    for (r = 0U; r < k; r++) {
        for (c = 0U; c < k; c++) {
            targets[n_pairs] = a_t[r][c];
            rows_r[n_pairs] = (uint8_t)r;
            cols_c[n_pairs] = (uint8_t)c;
            n_pairs++;
        }
    }

    if (tier == SELENE_TIER_AVX512 || tier == SELENE_TIER_AVX2) {
        while (idx + 4U <= n_pairs) {
            sample_ntt_x4(&targets[idx], rho, &rows_r[idx], &cols_c[idx], param_id, sc->states_x4);
            idx += 4U;
        }
    } else if (tier == SELENE_TIER_ARM64) {
        while (idx + 2U <= n_pairs) {
            sample_ntt_x2(&targets[idx], rho, &rows_r[idx], &cols_c[idx], param_id);
            idx += 2U;
        }
    }

    for (; idx < n_pairs; idx++) {
        sample_ntt_single(targets[idx], rho, rows_r[idx], cols_c[idx], param_id, &sc->xof);
    }
}

static void sample_cbd2_single(
    int16_t dst[288], const uint8_t seed[32], uint8_t nonce, uint8_t param_id, selene_scratch_t *sc) {
    uint8_t hdr[2];
    hdr[0] = param_id;
    hdr[1] = nonce;

    selene_shake256_init(&sc->xof);
    selene_shake256_absorb(&sc->xof, k_dom_cbd, sizeof(k_dom_cbd));
    selene_shake256_absorb(&sc->xof, hdr, sizeof(hdr));
    selene_shake256_absorb(&sc->xof, seed, 32U);
    selene_shake256_squeeze(&sc->xof, sc->cbd_bufs[0], 144U);
    selene_secure_wipe(&sc->xof, sizeof(sc->xof));

    selene_dispatch_cbd2(dst, sc->cbd_bufs[0]);
    selene_secure_wipe(sc->cbd_bufs[0], 144U);
}

static void sample_cbd2_batch(
    int16_t *dsts[], const uint8_t nonces[], size_t count,
    const uint8_t seed[32], uint8_t param_id, selene_scratch_t *sc) {
    selene_tier_t tier = selene_active_tier();
    size_t idx = 0U;

    if (tier == SELENE_TIER_AVX512 || tier == SELENE_TIER_AVX2) {
        uint8_t blk[SELENE_SHAKE256_RATE];
        while (idx + 2U <= count) {
            size_t batch = (count - idx >= 4U) ? 4U : (count - idx);
            size_t p, w;
            memset(sc->states_x4, 0, sizeof(sc->states_x4));
            for (p = 0U; p < 4U; p++) {
                uint8_t n_val = (p < batch) ? nonces[idx + p] : nonces[idx + batch - 1U];
                memset(blk, 0, sizeof(blk));
                memcpy(&blk[0], k_dom_cbd, sizeof(k_dom_cbd));
                blk[13] = param_id;
                blk[14] = n_val;
                memcpy(&blk[15], seed, 32U);
                blk[47] = 0x1FU;
                blk[SELENE_SHAKE256_RATE - 1U] = 0x80U;
                for (w = 0U; w < 17U; w++) {
                    sc->states_x4[w][p] = selene_load_le64(&blk[w * 8U]);
                }
            }
            selene_dispatch_keccak_f1600_x4(sc->states_x4);
            for (p = 0U; p < batch; p++) {
                for (w = 0U; w < 17U; w++) {
                    selene_store_le64(&sc->cbd_bufs[p][w * 8U], sc->states_x4[w][p]);
                }
            }
            selene_dispatch_keccak_f1600_x4(sc->states_x4);
            for (p = 0U; p < batch; p++) {
                selene_store_le64(&sc->cbd_bufs[p][136], sc->states_x4[0][p]);
                selene_dispatch_cbd2(dsts[idx + p], sc->cbd_bufs[p]);
            }
            selene_secure_wipe(blk, sizeof(blk));
            selene_secure_wipe(sc->states_x4, sizeof(sc->states_x4));
            selene_secure_wipe(sc->cbd_bufs, sizeof(sc->cbd_bufs));
            idx += batch;
        }
    } else if (tier == SELENE_TIER_ARM64) {
        SELENE_ALIGN64 uint64_t states2[25][2];
        uint8_t blk[SELENE_SHAKE256_RATE];
        while (idx + 2U <= count) {
            size_t p, w;
            memset(states2, 0, sizeof(states2));
            for (p = 0U; p < 2U; p++) {
                memset(blk, 0, sizeof(blk));
                memcpy(&blk[0], k_dom_cbd, sizeof(k_dom_cbd));
                blk[13] = param_id;
                blk[14] = nonces[idx + p];
                memcpy(&blk[15], seed, 32U);
                blk[47] = 0x1FU;
                blk[SELENE_SHAKE256_RATE - 1U] = 0x80U;
                for (w = 0U; w < 17U; w++) {
                    states2[w][p] = selene_load_le64(&blk[w * 8U]);
                }
            }
            selene_dispatch_keccak_f1600_x2(states2);
            for (p = 0U; p < 2U; p++) {
                for (w = 0U; w < 17U; w++) {
                    selene_store_le64(&sc->cbd_bufs[p][w * 8U], states2[w][p]);
                }
            }
            selene_dispatch_keccak_f1600_x2(states2);
            for (p = 0U; p < 2U; p++) {
                selene_store_le64(&sc->cbd_bufs[p][136], states2[0][p]);
                selene_dispatch_cbd2(dsts[idx + p], sc->cbd_bufs[p]);
            }
            selene_secure_wipe(blk, sizeof(blk));
            selene_secure_wipe(states2, sizeof(states2));
            selene_secure_wipe(sc->cbd_bufs, (size_t)2U * 144U);
            idx += 2U;
        }
    }

    for (; idx < count; idx++) {
        sample_cbd2_single(dsts[idx], seed, nonces[idx], param_id, sc);
    }
}

static void encode_message_leech(int16_t dst[264], const uint8_t msg33[33], selene_scratch_t *sc) {
    size_t blk, j;
    for (blk = 0U; blk < SELENE_LEECH_BLOCKS; blk++) {
        uint32_t m24 = selene_load_le24(&msg33[3U * blk]);
        size_t base = 24U * blk;
        leech_encode_block_body(sc->enc_block, m24);
        m24 = 0U;
        (void)m24;
        for (j = 0U; j < 24U; j++) {
            dst[base + j] = (int16_t)sc->enc_block[j];
        }
    }
    selene_secure_wipe(sc->enc_block, sizeof(sc->enc_block));
}

static void decode_message_leech(uint8_t dst[33], const uint16_t w[264], selene_scratch_t *sc) {
    size_t blk, j;
    for (blk = 0U; blk < SELENE_LEECH_BLOCKS; blk++) {
        size_t base = 24U * blk;
        uint32_t m24;
        for (j = 0U; j < 24U; j++) {
            sc->w_block[j] = w[base + j];
        }
        m24 = leech_decode_block_with_work(sc->w_block, sc->cvp_work, sc->cvp_best_x, sc->cvp_y);
        selene_store_le24(&dst[3U * blk], m24);
        m24 = 0U;
        (void)m24;
    }
    selene_secure_wipe(sc->w_block, sizeof(sc->w_block));
}

/* =========================================================================
 * 7. Core CPA-PKE & FO^(not-perp) CCA-KEM Execution Bodies
 * ========================================================================= */

static void pke_encrypt_with_at(
    uint8_t *ct_out,
    const int16_t *t_hat,
    const int16_t *a_t,
    const uint8_t msg33[33],
    const uint8_t pke_coins[32],
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    size_t k = spec->k;
    int16_t *cbd_dsts[9];
    uint8_t cbd_nonces[9];
    size_t i, j, c;

    /* Sample r[0..k-1] into poly_vec1, e1[0..k-1] into poly_vec2, e2 into poly2 */
    for (i = 0U; i < k; i++) {
        cbd_dsts[i] = sc->poly_vec1[i];
        cbd_nonces[i] = (uint8_t)i;
    }
    for (i = 0U; i < k; i++) {
        cbd_dsts[k + i] = sc->poly_vec2[i];
        cbd_nonces[k + i] = (uint8_t)(k + i);
    }
    cbd_dsts[2U * k] = sc->poly2;
    cbd_nonces[2U * k] = (uint8_t)(2U * k);

    sample_cbd2_batch(cbd_dsts, cbd_nonces, 2U * k + 1U, pke_coins, spec->id, sc);

    for (i = 0U; i < k; i++) {
        selene_dispatch_ntt288(sc->poly1, sc->poly_vec1[i]);
        memcpy(sc->poly_vec1[i], sc->poly1, SELENE_N * sizeof(int16_t));
    }

    /* Compute and pack u[0..k-1] */
    for (i = 0U; i < k; i++) {
        uint8_t *u_dst = &ct_out[i * spec->u_poly_bytes];
        memset(sc->poly1, 0, sizeof(sc->poly1));
        for (j = 0U; j < k; j++) {
            selene_dispatch_poly_mul_acc(
                sc->poly1, &a_t[(i * SELENE5_K + j) * SELENE_N], sc->poly_vec1[j]);
        }
        selene_dispatch_intt288(sc->poly3, sc->poly1);
        selene_dispatch_poly_add(sc->poly3, sc->poly_vec2[i]);

        if (spec->du == 12U) {
            selene_dispatch_pack_poly12(u_dst, sc->poly3);
        } else {
            for (c = 0U; c < SELENE_N; c++) {
                sc->u_comp[c] = selene_compress_d_splitrank(sc->poly3[c], spec->du);
            }
            pack_poly10(u_dst, sc->u_comp);
        }
    }

    /* Compute v = intt(sum_j t_hat[j] * r_hat[j]) + e2 + LeechEncode(msg33) */
    memset(sc->poly1, 0, sizeof(sc->poly1));
    for (j = 0U; j < k; j++) {
        selene_dispatch_poly_mul_acc(sc->poly1, &t_hat[j * SELENE_N], sc->poly_vec1[j]);
    }
    selene_dispatch_intt288(sc->poly3, sc->poly1);
    selene_dispatch_poly_add(sc->poly3, sc->poly2);

    encode_message_leech(sc->m_enc, msg33, sc);
    for (i = 0U; i < SELENE_V_COEFFS; i++) {
        sc->v_comp[i] = selene_compress_d_splitrank(selene_add_mod_q(sc->poly3[i], sc->m_enc[i]), spec->dv);
    }

    {
        uint8_t *v_dst = &ct_out[spec->u_bytes];
        if (spec->dv == 3U) {
            pack_v3(v_dst, sc->v_comp);
        } else if (spec->dv == 5U) {
            pack_v5(v_dst, sc->v_comp);
        } else {
            pack_v6(v_dst, sc->v_comp);
        }
    }
}

static void pke_decrypt_into(
    uint8_t msg_out[33],
    const int16_t *s_hat,
    const uint8_t *ct,
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    size_t k = spec->k;
    size_t i, j, c;

    for (i = 0U; i < k; i++) {
        const uint8_t *u_src = &ct[i * spec->u_poly_bytes];
        if (spec->du == 12U) {
            unpack_poly12_raw(sc->u_comp, u_src);
            for (c = 0U; c < SELENE_N; c++) {
                sc->poly1[c] = selene_decode12_mod_q(sc->u_comp[c]);
            }
        } else {
            unpack_poly10(sc->u_comp, u_src);
            for (c = 0U; c < SELENE_N; c++) {
                sc->poly1[c] = selene_decompress_d(sc->u_comp[c], spec->du);
            }
        }
        selene_dispatch_ntt288(sc->poly_vec1[i], sc->poly1);
    }

    {
        const uint8_t *v_src = &ct[spec->u_bytes];
        if (spec->dv == 3U) {
            unpack_v3(sc->v_comp, v_src);
        } else if (spec->dv == 5U) {
            unpack_v5(sc->v_comp, v_src);
        } else {
            unpack_v6(sc->v_comp, v_src);
        }
    }

    memset(sc->poly1, 0, sizeof(sc->poly1));
    for (j = 0U; j < k; j++) {
        selene_dispatch_poly_mul_acc(sc->poly1, &s_hat[j * SELENE_N], sc->poly_vec1[j]);
    }
    selene_dispatch_intt288(sc->poly2, sc->poly1);

    for (i = 0U; i < SELENE_V_COEFFS; i++) {
        int16_t v_dec = selene_decompress_d(sc->v_comp[i], spec->dv);
        sc->w_vec[i] = (uint16_t)selene_sub_mod_q(v_dec, sc->poly2[i]);
    }
    decode_message_leech(msg_out, sc->w_vec, sc);
}

static void keygen_expand_into(
    uint8_t *pk_out,
    uint8_t rho_out[32],
    uint8_t h_pk_out[32],
    int16_t t_hat_out[][SELENE_N],
    int16_t a_t_out[][SELENE5_K][SELENE_N],
    int16_t s_hat_out[][SELENE_N],
    const uint8_t d_seed[32],
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    size_t k = spec->k;
    int16_t *cbd_dsts[8];
    uint8_t cbd_nonces[8];
    size_t i, j;

    oracle_g(sc->g_buf, spec->id, d_seed, &sc->xof);
    memcpy(rho_out, &sc->g_buf[0], 32U);

    expand_at(a_t_out, rho_out, k, spec->id, sc);

    for (i = 0U; i < k; i++) {
        cbd_dsts[i] = sc->poly_vec1[i];
        cbd_nonces[i] = (uint8_t)i;
    }
    for (i = 0U; i < k; i++) {
        cbd_dsts[k + i] = sc->poly_vec2[i];
        cbd_nonces[k + i] = (uint8_t)(k + i);
    }
    sample_cbd2_batch(cbd_dsts, cbd_nonces, 2U * k, &sc->g_buf[32], spec->id, sc);

    for (i = 0U; i < k; i++) {
        selene_dispatch_ntt288(s_hat_out[i], sc->poly_vec1[i]);
        selene_dispatch_ntt288(t_hat_out[i], sc->poly_vec2[i]);
    }

    /* A[i][j] == a_t[j][i], so t_hat[i] = e_hat[i] + sum_j a_t[j][i] * s_hat[j]. */
    for (i = 0U; i < k; i++) {
        for (j = 0U; j < k; j++) {
            selene_dispatch_poly_mul_acc(t_hat_out[i], a_t_out[j][i], s_hat_out[j]);
        }
        selene_dispatch_pack_poly12(&pk_out[i * 432U], t_hat_out[i]);
    }
    memcpy(&pk_out[k * 432U], rho_out, 32U);
    if (h_pk_out != NULL) {
        oracle_pk(h_pk_out, spec->id, pk_out, spec->pk_bytes, &sc->xof);
    }
}

static int pk_parse_into(
    uint8_t *pk_out,
    uint8_t rho_out[32],
    uint8_t h_pk_out[32],
    int16_t t_hat_out[][SELENE_N],
    int16_t a_t_out[][SELENE5_K][SELENE_N],
    const uint8_t *pk_in,
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    uint32_t bad = 0U;
    size_t i;

    for (i = 0U; i < spec->k; i++) {
        bad |= selene_dispatch_unpack_poly12_strict(t_hat_out[i], &pk_in[i * 432U]);
    }
    if (bad != 0U) {
        return -1;
    }

    if (pk_out != NULL && pk_out != pk_in) {
        memcpy(pk_out, pk_in, spec->pk_bytes);
    }
    memcpy(rho_out, &pk_in[spec->k * 432U], 32U);
    expand_at(a_t_out, rho_out, spec->k, spec->id, sc);
    oracle_pk(h_pk_out, spec->id, pk_in, spec->pk_bytes, &sc->xof);
    return 0;
}

static void encaps_parsed_with_scratch(
    uint8_t *ct_out,
    uint8_t ss_out[32],
    const int16_t *t_hat,
    const int16_t *a_t,
    const uint8_t h_pk[32],
    const uint8_t coins[33],
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    memcpy(sc->msg_buf, coins, SELENE_MESSAGE_SIZE);
    oracle_h(sc->kr_buf, spec->id, sc->msg_buf, h_pk, &sc->xof);
    pke_encrypt_with_at(ct_out, t_hat, a_t, sc->msg_buf, &sc->kr_buf[32], spec, sc);
    oracle_kdf(ss_out, spec->id, &sc->kr_buf[0], ct_out, spec->ct_bytes, &sc->xof);
}

static void decaps_with_scratch(
    uint8_t ss_out[32],
    const int16_t *t_hat,
    const int16_t *a_t,
    const uint8_t h_pk[32],
    const int16_t *s_hat,
    const uint8_t z[32],
    const uint8_t *ct,
    const selene_suite_params_t *spec,
    selene_scratch_t *sc) {
    uint32_t eq;
    uint32_t sel_mask;
    size_t i;

    pke_decrypt_into(sc->msg_buf, s_hat, ct, spec, sc);
    oracle_h(sc->kr_buf, spec->id, sc->msg_buf, h_pk, &sc->xof);
    pke_encrypt_with_at(sc->ct_prime, t_hat, a_t, sc->msg_buf, &sc->kr_buf[32], spec, sc);

    oracle_kdf(sc->ss_ok, spec->id, &sc->kr_buf[0], ct, spec->ct_bytes, &sc->xof);
    oracle_rej(sc->ss_rej, spec->id, z, ct, spec->ct_bytes, &sc->xof);

    eq = selene_ct_eq(ct, sc->ct_prime, spec->ct_bytes);
    sel_mask = (uint32_t)selene_ct_mask_u64(eq) & 0xFFU;
    for (i = 0U; i < SELENE_SHARED_SECRET_SIZE; i++) {
        ss_out[i] = (uint8_t)(((uint32_t)sc->ss_rej[i] & ~sel_mask) |
                              ((uint32_t)sc->ss_ok[i] & sel_mask));
    }
}

/* =========================================================================
 * 8. SELENE_NOINLINE_NOCLONE Execution Bodies & Public KEM Entry Points
 * ========================================================================= */

/* NOLINTBEGIN(bugprone-macro-parentheses) */
#define SELENE_DEFINE_LEVEL_API(LVL, PK_T, SK_T, PARAMS) \
    static SELENE_NOINLINE_NOCLONE void selene##LVL##_sk_expand_body( \
        SK_T *out_sk, const uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        selene_scratch_t sc; \
        uint8_t seed_copy[SELENE_SECRET_KEY_SEED_SIZE]; \
        memset(&sc, 0, sizeof(sc)); \
        memcpy(seed_copy, dk_seed, sizeof(seed_copy)); \
        keygen_expand_into(out_sk->pub.pk_bytes, out_sk->pub.rho, out_sk->pub.h_pk, \
                           out_sk->pub.t_hat, out_sk->pub.a_t, out_sk->s_hat, \
                           &seed_copy[0], &(PARAMS), &sc); \
        memcpy(out_sk->z, &seed_copy[32], 32U); \
        selene_secure_wipe(seed_copy, sizeof(seed_copy)); \
        selene_secure_wipe(&sc, sizeof(sc)); \
    } \
    int selene##LVL##_sk_expand( \
        SK_T *out_sk, const uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        if (out_sk == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        selene##LVL##_sk_expand_body(out_sk, dk_seed); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs(); \
        return 0; \
    } \
    void selene##LVL##_sk_zeroize(SK_T *sk) { \
        selene_zeroize(sk, sizeof(*sk)); \
    } \
    static SELENE_NOINLINE_NOCLONE int selene##LVL##_pk_parse_body( \
        PK_T *out_pk, const uint8_t pk_bytes[SELENE##LVL##_PUBLIC_KEY_SIZE]) { \
        selene_scratch_t sc; \
        int rc; \
        memset(&sc, 0, sizeof(sc)); \
        rc = pk_parse_into(out_pk->pk_bytes, out_pk->rho, out_pk->h_pk, \
                           out_pk->t_hat, out_pk->a_t, pk_bytes, &(PARAMS), &sc); \
        if (rc != 0) { \
            selene_secure_wipe(out_pk, sizeof(*out_pk)); \
        } \
        selene_secure_wipe(&sc, sizeof(sc)); \
        return rc; \
    } \
    int selene##LVL##_pk_parse( \
        PK_T *out_pk, const uint8_t pk_bytes[SELENE##LVL##_PUBLIC_KEY_SIZE]) { \
        int rc; \
        if (out_pk == NULL || pk_bytes == NULL) { \
            return -1; \
        } \
        rc = selene##LVL##_pk_parse_body(out_pk, pk_bytes); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs_keep_retval(); \
        return rc; \
    } \
    static SELENE_NOINLINE_NOCLONE void selene##LVL##_keygen_derand_body( \
        uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE], \
        uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE], \
        const uint8_t seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        SK_T sk; \
        selene_scratch_t sc; \
        uint8_t seed_copy[SELENE_SECRET_KEY_SEED_SIZE]; \
        memset(&sc, 0, sizeof(sc)); \
        memcpy(seed_copy, seed, sizeof(seed_copy)); \
        keygen_expand_into(pk, sk.pub.rho, NULL, sk.pub.t_hat, sk.pub.a_t, sk.s_hat, \
                           &seed_copy[0], &(PARAMS), &sc); \
        memcpy(dk_seed, seed_copy, sizeof(seed_copy)); \
        selene_secure_wipe(seed_copy, sizeof(seed_copy)); \
        selene_secure_wipe(&sk, sizeof(sk)); \
        selene_secure_wipe(&sc, sizeof(sc)); \
    } \
    int selene##LVL##_keygen_derand( \
        uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE], \
        uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE], \
        const uint8_t seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        if (pk == NULL || dk_seed == NULL || seed == NULL) { \
            return -1; \
        } \
        selene##LVL##_keygen_derand_body(pk, dk_seed, seed); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs(); \
        return 0; \
    } \
    int selene##LVL##_keygen( \
        uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE], \
        uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        uint8_t seed[SELENE_SECRET_KEY_SEED_SIZE]; \
        int rc; \
        if (pk == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        if (selene_randombytes(seed, sizeof(seed)) != 0) { \
            selene_secure_wipe(pk, SELENE##LVL##_PUBLIC_KEY_SIZE); \
            selene_secure_wipe(dk_seed, SELENE_SECRET_KEY_SEED_SIZE); \
            return -1; \
        } \
        rc = selene##LVL##_keygen_derand(pk, dk_seed, seed); \
        selene_secure_wipe(seed, sizeof(seed)); \
        selene_clobber_scratch_regs_keep_retval(); \
        return rc; \
    } \
    static SELENE_NOINLINE_NOCLONE void selene##LVL##_encaps_pk_derand_body( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const PK_T *pk, \
        const uint8_t coins[SELENE_COINS_SIZE]) { \
        selene_scratch_t sc; \
        memset(&sc, 0, sizeof(sc)); \
        encaps_parsed_with_scratch(ct, ss, &pk->t_hat[0][0], &pk->a_t[0][0][0], pk->h_pk, coins, &(PARAMS), &sc); \
        selene_secure_wipe(&sc, sizeof(sc)); \
    } \
    int selene##LVL##_encaps_pk_derand( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const PK_T *pk, \
        const uint8_t coins[SELENE_COINS_SIZE]) { \
        if (ct == NULL || ss == NULL || pk == NULL || coins == NULL) { \
            return -1; \
        } \
        selene##LVL##_encaps_pk_derand_body(ct, ss, pk, coins); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs(); \
        return 0; \
    } \
    int selene##LVL##_encaps_pk( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const PK_T *pk) { \
        uint8_t coins[SELENE_COINS_SIZE]; \
        int rc; \
        if (ct == NULL || ss == NULL || pk == NULL) { \
            return -1; \
        } \
        if (selene_randombytes(coins, sizeof(coins)) != 0) { \
            selene_secure_wipe(ct, SELENE##LVL##_CIPHERTEXT_SIZE); \
            selene_secure_wipe(ss, SELENE_SHARED_SECRET_SIZE); \
            return -1; \
        } \
        rc = selene##LVL##_encaps_pk_derand(ct, ss, pk, coins); \
        selene_secure_wipe(coins, sizeof(coins)); \
        selene_clobber_scratch_regs_keep_retval(); \
        return rc; \
    } \
    static SELENE_NOINLINE_NOCLONE int selene##LVL##_encaps_derand_body( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE], \
        const uint8_t coins[SELENE_COINS_SIZE]) { \
        PK_T parsed; \
        selene_scratch_t sc; \
        memset(&sc, 0, sizeof(sc)); \
        if (pk_parse_into(NULL, parsed.rho, parsed.h_pk, parsed.t_hat, parsed.a_t, pk, &(PARAMS), &sc) != 0) { \
            selene_secure_wipe(ct, SELENE##LVL##_CIPHERTEXT_SIZE); \
            selene_secure_wipe(ss, SELENE_SHARED_SECRET_SIZE); \
            selene_secure_wipe(&parsed, sizeof(parsed)); \
            selene_secure_wipe(&sc, sizeof(sc)); \
            return -1; \
        } \
        encaps_parsed_with_scratch(ct, ss, &parsed.t_hat[0][0], &parsed.a_t[0][0][0], parsed.h_pk, coins, &(PARAMS), &sc); \
        selene_secure_wipe(&parsed, sizeof(parsed)); \
        selene_secure_wipe(&sc, sizeof(sc)); \
        return 0; \
    } \
    int selene##LVL##_encaps_derand( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE], \
        const uint8_t coins[SELENE_COINS_SIZE]) { \
        int rc; \
        if (ct == NULL || ss == NULL || pk == NULL || coins == NULL) { \
            return -1; \
        } \
        rc = selene##LVL##_encaps_derand_body(ct, ss, pk, coins); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs_keep_retval(); \
        return rc; \
    } \
    static SELENE_NOINLINE_NOCLONE int selene##LVL##_encaps_body( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE]) { \
        PK_T parsed; \
        selene_scratch_t sc; \
        uint8_t coins[SELENE_COINS_SIZE]; \
        memset(&sc, 0, sizeof(sc)); \
        if (pk_parse_into(NULL, parsed.rho, parsed.h_pk, parsed.t_hat, parsed.a_t, pk, &(PARAMS), &sc) != 0) { \
            selene_secure_wipe(ct, SELENE##LVL##_CIPHERTEXT_SIZE); \
            selene_secure_wipe(ss, SELENE_SHARED_SECRET_SIZE); \
            selene_secure_wipe(&parsed, sizeof(parsed)); \
            selene_secure_wipe(&sc, sizeof(sc)); \
            return -1; \
        } \
        if (selene_randombytes(coins, sizeof(coins)) != 0) { \
            selene_secure_wipe(ct, SELENE##LVL##_CIPHERTEXT_SIZE); \
            selene_secure_wipe(ss, SELENE_SHARED_SECRET_SIZE); \
            selene_secure_wipe(&parsed, sizeof(parsed)); \
            selene_secure_wipe(&sc, sizeof(sc)); \
            return -1; \
        } \
        encaps_parsed_with_scratch(ct, ss, &parsed.t_hat[0][0], &parsed.a_t[0][0][0], parsed.h_pk, coins, &(PARAMS), &sc); \
        selene_secure_wipe(coins, sizeof(coins)); \
        selene_secure_wipe(&parsed, sizeof(parsed)); \
        selene_secure_wipe(&sc, sizeof(sc)); \
        return 0; \
    } \
    int selene##LVL##_encaps( \
        uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t pk[SELENE##LVL##_PUBLIC_KEY_SIZE]) { \
        int rc; \
        if (ct == NULL || ss == NULL || pk == NULL) { \
            return -1; \
        } \
        rc = selene##LVL##_encaps_body(ct, ss, pk); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs_keep_retval(); \
        return rc; \
    } \
    static SELENE_NOINLINE_NOCLONE void selene##LVL##_decaps_body( \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        const SK_T *sk) { \
        selene_scratch_t sc; \
        memset(&sc, 0, sizeof(sc)); \
        decaps_with_scratch(ss, &sk->pub.t_hat[0][0], &sk->pub.a_t[0][0][0], sk->pub.h_pk, \
                            &sk->s_hat[0][0], sk->z, ct, &(PARAMS), &sc); \
        selene_secure_wipe(&sc, sizeof(sc)); \
    } \
    int selene##LVL##_decaps( \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        const SK_T *sk) { \
        if (ss == NULL || ct == NULL || sk == NULL) { \
            return -1; \
        } \
        selene##LVL##_decaps_body(ss, ct, sk); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs(); \
        return 0; \
    } \
    static SELENE_NOINLINE_NOCLONE void selene##LVL##_decaps_seed_body( \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        const uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        SK_T sk; \
        selene_scratch_t sc; \
        uint8_t seed_copy[SELENE_SECRET_KEY_SEED_SIZE]; \
        memset(&sc, 0, sizeof(sc)); \
        memcpy(seed_copy, dk_seed, sizeof(seed_copy)); \
        keygen_expand_into(sk.pub.pk_bytes, sk.pub.rho, sk.pub.h_pk, \
                           sk.pub.t_hat, sk.pub.a_t, sk.s_hat, \
                           &seed_copy[0], &(PARAMS), &sc); \
        decaps_with_scratch(ss, &sk.pub.t_hat[0][0], &sk.pub.a_t[0][0][0], sk.pub.h_pk, \
                            &sk.s_hat[0][0], &seed_copy[32], ct, &(PARAMS), &sc); \
        selene_secure_wipe(seed_copy, sizeof(seed_copy)); \
        selene_secure_wipe(&sk, sizeof(sk)); \
        selene_secure_wipe(&sc, sizeof(sc)); \
    } \
    int selene##LVL##_decaps_seed( \
        uint8_t ss[SELENE_SHARED_SECRET_SIZE], \
        const uint8_t ct[SELENE##LVL##_CIPHERTEXT_SIZE], \
        const uint8_t dk_seed[SELENE_SECRET_KEY_SEED_SIZE]) { \
        if (ss == NULL || ct == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        selene##LVL##_decaps_seed_body(ss, ct, dk_seed); \
        selene_wipe_c_stack(); \
        selene_clobber_scratch_regs(); \
        return 0; \
    }

SELENE_DEFINE_LEVEL_API(1, selene1_pk_t, selene1_sk_t, g_params_selene1)
SELENE_DEFINE_LEVEL_API(3, selene3_pk_t, selene3_sk_t, g_params_selene3)
SELENE_DEFINE_LEVEL_API(5, selene5_pk_t, selene5_sk_t, g_params_selene5)
/* NOLINTEND(bugprone-macro-parentheses) */
