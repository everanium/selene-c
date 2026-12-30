/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef SELENE_INTERNAL_H
#define SELENE_INTERNAL_H

#include "selene.h"
#include <string.h>

#ifndef __has_attribute
#define __has_attribute(x) 0
#endif

#ifndef __has_feature
#define __has_feature(x) 0
#endif

#if __has_feature(memory_sanitizer)
#include <sanitizer/msan_interface.h>
#define SELENE_MSAN_UNPOISON(p, n) __msan_unpoison((p), (n))
#else
#define SELENE_MSAN_UNPOISON(p, n) ((void)(p), (void)(n))
#endif

#if defined(_MSC_VER)
#include <intrin.h>
#ifndef InterlockedCompareExchange
#define InterlockedCompareExchange _InterlockedCompareExchange
#endif
#define SELENE_ALIGN64 __declspec(align(64))
#define SELENE_NOINLINE __declspec(noinline)
#define SELENE_NOINLINE_NOCLONE __declspec(noinline)
#define SELENE_NO_STACK_PROTECTOR __declspec(safebuffers)
#define SELENE_INTERNAL
#elif defined(__clang__)
#define SELENE_ALIGN64 __attribute__((aligned(64)))
#if __has_attribute(noipa)
#define SELENE_NOINLINE __attribute__((noinline, noipa))
#else
#define SELENE_NOINLINE __attribute__((noinline))
#endif
#define SELENE_NOINLINE_NOCLONE SELENE_NOINLINE
#if __has_attribute(no_stack_protector)
#define SELENE_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#else
#define SELENE_NO_STACK_PROTECTOR
#endif
#if defined(__ELF__)
#define SELENE_INTERNAL __attribute__((visibility("hidden")))
#else
#define SELENE_INTERNAL
#endif
#elif defined(__GNUC__)
#define SELENE_ALIGN64 __attribute__((aligned(64)))
#if __has_attribute(noipa) || (__GNUC__ >= 8)
#define SELENE_NOINLINE __attribute__((noinline, noipa))
#else
#define SELENE_NOINLINE __attribute__((noinline, noclone))
#endif
#define SELENE_NOINLINE_NOCLONE SELENE_NOINLINE
#if __has_attribute(no_stack_protector)
#define SELENE_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#elif __GNUC__ >= 11
#define SELENE_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#else
#define SELENE_NO_STACK_PROTECTOR
#endif
#if defined(__ELF__)
#define SELENE_INTERNAL __attribute__((visibility("hidden")))
#else
#define SELENE_INTERNAL
#endif
#else
#define SELENE_ALIGN64
#define SELENE_NOINLINE
#define SELENE_NOINLINE_NOCLONE
#define SELENE_NO_STACK_PROTECTOR
#define SELENE_INTERNAL
#endif

/* Compiler memory barrier preventing dead-store elimination and reordering. */
static inline void selene_compiler_barrier(void) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : : : "memory");
#elif defined(_MSC_VER)
    _ReadWriteBarrier();
#endif
}

/* DSE-resistant buffer zeroization. */
static inline void selene_secure_wipe(void *ptr, size_t len) {
    if (ptr == NULL || len == 0U) {
        return;
    }
#if defined(__GNUC__) || defined(__clang__)
    memset(ptr, 0, len);
    __asm__ __volatile__("" : : "r"(ptr) : "memory");
#else
    {
        volatile uint8_t *p = (volatile uint8_t *)ptr;
        size_t i;
        for (i = 0U; i < len; i++) {
            p[i] = 0U;
        }
    }
#if defined(_MSC_VER)
    _ReadWriteBarrier();
#endif
#endif
}

/* =========================================================================
 * Register-Pure Endian-Portable Byte Helpers & Constant-Time Primitives
 * (Never takes &scalar so secret scalars stay in registers even at -O0)
 * ========================================================================= */

static inline uint32_t selene_load_le24(const uint8_t *p) {
    return ((uint32_t)p[0]) |
           ((uint32_t)p[1] << 8U) |
           ((uint32_t)p[2] << 16U);
}

static inline void selene_store_le24(uint8_t *p, uint32_t v) {
    p[0] = (uint8_t)(v & 0xFFU);
    p[1] = (uint8_t)((v >> 8U) & 0xFFU);
    p[2] = (uint8_t)((v >> 16U) & 0xFFU);
}

static inline uint32_t selene_load_le32(const uint8_t *p) {
    return ((uint32_t)p[0]) |
           ((uint32_t)p[1] << 8U) |
           ((uint32_t)p[2] << 16U) |
           ((uint32_t)p[3] << 24U);
}

static inline void selene_store_le32(uint8_t *p, uint32_t v) {
    p[0] = (uint8_t)(v & 0xFFU);
    p[1] = (uint8_t)((v >> 8U) & 0xFFU);
    p[2] = (uint8_t)((v >> 16U) & 0xFFU);
    p[3] = (uint8_t)((v >> 24U) & 0xFFU);
}

static inline uint64_t selene_load_le64(const uint8_t *p) {
    return ((uint64_t)p[0]) |
           ((uint64_t)p[1] << 8U) |
           ((uint64_t)p[2] << 16U) |
           ((uint64_t)p[3] << 24U) |
           ((uint64_t)p[4] << 32U) |
           ((uint64_t)p[5] << 40U) |
           ((uint64_t)p[6] << 48U) |
           ((uint64_t)p[7] << 56U);
}

static inline void selene_store_le64(uint8_t *p, uint64_t v) {
    p[0] = (uint8_t)(v & 0xFFULL);
    p[1] = (uint8_t)((v >> 8U) & 0xFFULL);
    p[2] = (uint8_t)((v >> 16U) & 0xFFULL);
    p[3] = (uint8_t)((v >> 24U) & 0xFFULL);
    p[4] = (uint8_t)((v >> 32U) & 0xFFULL);
    p[5] = (uint8_t)((v >> 40U) & 0xFFULL);
    p[6] = (uint8_t)((v >> 48U) & 0xFFULL);
    p[7] = (uint8_t)((v >> 56U) & 0xFFULL);
}

static inline uint64_t selene_rotl64(uint64_t x, unsigned int r) {
    r &= 63U;
    if (r == 0U) {
        return x;
    }
    return (x << r) | (x >> (64U - r));
}

/* Pure-unsigned C99 sign-mask of int32_t: returns 0xFFFFFFFFU if x < 0, else 0U. */
static inline uint32_t selene_sra31_u32(int32_t x) {
    return 0U - ((uint32_t)x >> 31U);
}

/* Pure-unsigned C99 arithmetic right shift of int32_t by s in 1..31. */
static inline int32_t selene_asr32(int32_t x, unsigned int s) {
    uint32_t ux = (uint32_t)x;
    uint32_t sign = 0U - (ux >> 31U);
    return (int32_t)((ux >> s) | (sign << (32U - s)));
}

static inline uint32_t selene_ct_barrier_u32(uint32_t x) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(x));
#else
    {
        volatile uint32_t czero = 0U;
        x ^= czero;
    }
#endif
    return x;
}

static inline uint64_t selene_ct_mask_u64(uint32_t bit) {
    uint64_t m = 0ULL - (uint64_t)(bit & 1U);
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(m));
#else
    {
        volatile uint64_t czero = 0ULL;
        m ^= czero;
    }
#endif
    return m;
}

/* Constant-time unsigned 64-bit comparison: returns 1ULL if a < b, else 0ULL. */
static inline uint64_t selene_ct_lt64(uint64_t a, uint64_t b) {
    return ((~a & b) | ((~(a ^ b)) & (a - b))) >> 63U;
}

/* Constant-time byte array equality check (returns 1U if equal, 0U otherwise). */
static inline uint32_t selene_ct_eq(const uint8_t *a, const uint8_t *b, size_t len) {
    uint64_t diff = 0ULL;
    size_t i = 0U;
    for (; i + 8U <= len; i += 8U) {
        diff |= selene_load_le64(&a[i]) ^ selene_load_le64(&b[i]);
    }
    for (; i < len; i++) {
        diff |= (uint64_t)(a[i] ^ b[i]);
    }
    return (uint32_t)(1ULL & (~(diff | (0ULL - diff)) >> 63U));
}

/* =========================================================================
 * Algebraic Constants & Tables (constants.c)
 * ========================================================================= */

#define SELENE_HALF_N               144U
#define SELENE_SHAKE256_RATE        136U
#define SELENE_NTT_OMEGA6           ((int16_t)723)
#define SELENE_NTT_OMEGA3           ((int16_t)722)
#define SELENE_NTT_INV3             ((int16_t)2305)
#define SELENE_NTT_INV_DIFF_OMEGA6  ((int16_t)1823)
#define SELENE_BARRETT_MULT26       19412ULL
#define SELENE_BARRETT_SHIFT26      26U
#define SELENE_SPLITRANK_MULT36     19878357ULL
#define SELENE_SPLITRANK_SHIFT36    36U
#define SELENE_TWO_Q                6914
#define SELENE_FOUR_Q               13828
#define SELENE_INF_I32              ((int32_t)0x58000000)

typedef struct {
    uint8_t row_idx;
    uint8_t nbits;
    uint8_t entries[24];
} selene_m24_row_t;

extern SELENE_ALIGN64 const uint64_t selene_keccak_rc[24] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_ntt_lo_r2[15] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_ntt_hi_r2[15] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_ntt_lo_r3[64][2] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_ntt_hi_r3[64][2] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_intt_lo_r3[64][2] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_intt_hi_r3[64][2] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_intt_lo_r2[15] SELENE_INTERNAL;
extern SELENE_ALIGN64 const int16_t selene_intt_hi_r2[15] SELENE_INTERNAL;
extern SELENE_ALIGN64 const selene_m24_row_t selene_m24_hnf_mod4[19] SELENE_INTERNAL;
extern SELENE_ALIGN64 const uint8_t selene_h6_codewords[64][6] SELENE_INTERNAL;
extern SELENE_ALIGN64 const uint8_t selene_mog_cols[4][2][2] SELENE_INTERNAL;

/* =========================================================================
 * CPU Detection (cpu.c, cpu_amd64.c, cpu_arm64.c, cpu_other.c)
 * ========================================================================= */

SELENE_INTERNAL selene_tier_t selene_detect_hardware_tier(void);
SELENE_INTERNAL bool selene_check_tier_supported(selene_tier_t tier);
SELENE_INTERNAL bool selene_cpu_has_avx2(void);
SELENE_INTERNAL bool selene_cpu_has_avx512(void);
SELENE_INTERNAL bool selene_cpu_has_arm64_neon(void);

#if defined(_MSC_VER)
extern volatile long selene_g_active_tier;
#elif defined(__GNUC__) || defined(__clang__)
extern int selene_g_active_tier SELENE_INTERNAL;
#else
extern volatile int selene_g_active_tier;
#endif

static inline selene_tier_t selene_active_tier(void) {
#if defined(_MSC_VER)
    long v = InterlockedCompareExchange((volatile long *)&selene_g_active_tier, 0, 0);
    return (v == 0) ? selene_tier_code() : (selene_tier_t)v;
#elif defined(__GNUC__) || defined(__clang__)
    int v = __atomic_load_n(&selene_g_active_tier, __ATOMIC_ACQUIRE);
    return (v == 0) ? selene_tier_code() : (selene_tier_t)v;
#else
    return selene_tier_code();
#endif
}

/* =========================================================================
 * Scratch SIMD & GPR Register Scrubbing Helper
 * ========================================================================= */

static inline void selene_clobber_scratch_regs(void) {
#if (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
#if !defined(SELENE_FORCE_PORTABLE) && !defined(SELENE_PUREC_ONLY)
    if (selene_tier_supported(SELENE_TIER_AVX512)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vpxord %%zmm16, %%zmm16, %%zmm16\n\t"
            "vpxord %%zmm17, %%zmm17, %%zmm17\n\t"
            "vpxord %%zmm18, %%zmm18, %%zmm18\n\t"
            "vpxord %%zmm19, %%zmm19, %%zmm19\n\t"
            "vpxord %%zmm20, %%zmm20, %%zmm20\n\t"
            "vpxord %%zmm21, %%zmm21, %%zmm21\n\t"
            "vpxord %%zmm22, %%zmm22, %%zmm22\n\t"
            "vpxord %%zmm23, %%zmm23, %%zmm23\n\t"
            "vpxord %%zmm24, %%zmm24, %%zmm24\n\t"
            "vpxord %%zmm25, %%zmm25, %%zmm25\n\t"
            "vpxord %%zmm26, %%zmm26, %%zmm26\n\t"
            "vpxord %%zmm27, %%zmm27, %%zmm27\n\t"
            "vpxord %%zmm28, %%zmm28, %%zmm28\n\t"
            "vpxord %%zmm29, %%zmm29, %%zmm29\n\t"
            "vpxord %%zmm30, %%zmm30, %%zmm30\n\t"
            "vpxord %%zmm31, %%zmm31, %%zmm31\n\t"
            "kxorw %%k1, %%k1, %%k1\n\t"
            "kxorw %%k2, %%k2, %%k2\n\t"
            "kxorw %%k3, %%k3, %%k3\n\t"
            "kxorw %%k4, %%k4, %%k4\n\t"
            "kxorw %%k5, %%k5, %%k5\n\t"
            "kxorw %%k6, %%k6, %%k6\n\t"
            "kxorw %%k7, %%k7, %%k7\n\t"
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%eax, %%eax\n\t"
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
    if (selene_tier_supported(SELENE_TIER_AVX2)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%eax, %%eax\n\t"
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
#endif
    __asm__ __volatile__(
        "pxor %%xmm0, %%xmm0\n\t"
        "pxor %%xmm1, %%xmm1\n\t"
        "pxor %%xmm2, %%xmm2\n\t"
        "pxor %%xmm3, %%xmm3\n\t"
        "pxor %%xmm4, %%xmm4\n\t"
        "pxor %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
        "pxor %%xmm6, %%xmm6\n\t"
        "pxor %%xmm7, %%xmm7\n\t"
        "pxor %%xmm8, %%xmm8\n\t"
        "pxor %%xmm9, %%xmm9\n\t"
        "pxor %%xmm10, %%xmm10\n\t"
        "pxor %%xmm11, %%xmm11\n\t"
        "pxor %%xmm12, %%xmm12\n\t"
        "pxor %%xmm13, %%xmm13\n\t"
        "pxor %%xmm14, %%xmm14\n\t"
        "pxor %%xmm15, %%xmm15\n\t"
        "xorl %%esi, %%esi\n\t"
        "xorl %%edi, %%edi\n\t"
#endif
        "xorl %%eax, %%eax\n\t"
        "xorl %%ecx, %%ecx\n\t"
        "xorl %%edx, %%edx\n\t"
        "xorl %%r8d, %%r8d\n\t"
        "xorl %%r9d, %%r9d\n\t"
        "xorl %%r10d, %%r10d\n\t"
        "xorl %%r11d, %%r11d"
        :
        :
        : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
          "rsi", "rdi",
          "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
          "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
          "cc", "memory");
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#if !defined(SELENE_FORCE_PORTABLE) && !defined(SELENE_PUREC_ONLY) && (defined(__ARM_NEON) || defined(_M_ARM64))
    if (selene_tier_supported(SELENE_TIER_ARM64)) {
        __asm__ __volatile__(
            "eor v0.16b, v0.16b, v0.16b\n\t"
            "eor v1.16b, v1.16b, v1.16b\n\t"
            "eor v2.16b, v2.16b, v2.16b\n\t"
            "eor v3.16b, v3.16b, v3.16b\n\t"
            "eor v4.16b, v4.16b, v4.16b\n\t"
            "eor v5.16b, v5.16b, v5.16b\n\t"
            "eor v6.16b, v6.16b, v6.16b\n\t"
            "eor v7.16b, v7.16b, v7.16b\n\t"
            "ins v8.d[1], xzr\n\t"
            "ins v9.d[1], xzr\n\t"
            "ins v10.d[1], xzr\n\t"
            "ins v11.d[1], xzr\n\t"
            "ins v12.d[1], xzr\n\t"
            "ins v13.d[1], xzr\n\t"
            "ins v14.d[1], xzr\n\t"
            "ins v15.d[1], xzr\n\t"
            "eor v16.16b, v16.16b, v16.16b\n\t"
            "eor v17.16b, v17.16b, v17.16b\n\t"
            "eor v18.16b, v18.16b, v18.16b\n\t"
            "eor v19.16b, v19.16b, v19.16b\n\t"
            "eor v20.16b, v20.16b, v20.16b\n\t"
            "eor v21.16b, v21.16b, v21.16b\n\t"
            "eor v22.16b, v22.16b, v22.16b\n\t"
            "eor v23.16b, v23.16b, v23.16b\n\t"
            "eor v24.16b, v24.16b, v24.16b\n\t"
            "eor v25.16b, v25.16b, v25.16b\n\t"
            "eor v26.16b, v26.16b, v26.16b\n\t"
            "eor v27.16b, v27.16b, v27.16b\n\t"
            "eor v28.16b, v28.16b, v28.16b\n\t"
            "eor v29.16b, v29.16b, v29.16b\n\t"
            "eor v30.16b, v30.16b, v30.16b\n\t"
            "eor v31.16b, v31.16b, v31.16b"
            :
            :
            : "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
              "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23",
              "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
              "memory");
    }
#endif
    __asm__ __volatile__(
        "mov x0, xzr\n\t"
        "mov x1, xzr\n\t"
        "mov x2, xzr\n\t"
        "mov x3, xzr\n\t"
        "mov x4, xzr\n\t"
        "mov x5, xzr\n\t"
        "mov x6, xzr\n\t"
        "mov x7, xzr\n\t"
        "mov x8, xzr\n\t"
        "mov x9, xzr\n\t"
        "mov x10, xzr\n\t"
        "mov x11, xzr\n\t"
        "mov x12, xzr\n\t"
        "mov x13, xzr\n\t"
        "mov x14, xzr\n\t"
        "mov x15, xzr\n\t"
        "mov x16, xzr\n\t"
        "mov x17, xzr"
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
        "\n\tmov x18, xzr"
#endif
        :
        :
        : "x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7", "x8",
          "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17",
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
          "x18",
#endif
          "memory");
#else
    selene_compiler_barrier();
#endif
}

/* Scrubs volatile registers EXCEPT eax/w0 so uint32_t-returning entry points preserve return value. */
static inline void selene_clobber_scratch_regs_keep_retval(void) {
#if (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
#if !defined(SELENE_FORCE_PORTABLE) && !defined(SELENE_PUREC_ONLY)
    if (selene_tier_supported(SELENE_TIER_AVX512)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vpxord %%zmm16, %%zmm16, %%zmm16\n\t"
            "vpxord %%zmm17, %%zmm17, %%zmm17\n\t"
            "vpxord %%zmm18, %%zmm18, %%zmm18\n\t"
            "vpxord %%zmm19, %%zmm19, %%zmm19\n\t"
            "vpxord %%zmm20, %%zmm20, %%zmm20\n\t"
            "vpxord %%zmm21, %%zmm21, %%zmm21\n\t"
            "vpxord %%zmm22, %%zmm22, %%zmm22\n\t"
            "vpxord %%zmm23, %%zmm23, %%zmm23\n\t"
            "vpxord %%zmm24, %%zmm24, %%zmm24\n\t"
            "vpxord %%zmm25, %%zmm25, %%zmm25\n\t"
            "vpxord %%zmm26, %%zmm26, %%zmm26\n\t"
            "vpxord %%zmm27, %%zmm27, %%zmm27\n\t"
            "vpxord %%zmm28, %%zmm28, %%zmm28\n\t"
            "vpxord %%zmm29, %%zmm29, %%zmm29\n\t"
            "vpxord %%zmm30, %%zmm30, %%zmm30\n\t"
            "vpxord %%zmm31, %%zmm31, %%zmm31\n\t"
            "kxorw %%k1, %%k1, %%k1\n\t"
            "kxorw %%k2, %%k2, %%k2\n\t"
            "kxorw %%k3, %%k3, %%k3\n\t"
            "kxorw %%k4, %%k4, %%k4\n\t"
            "kxorw %%k5, %%k5, %%k5\n\t"
            "kxorw %%k6, %%k6, %%k6\n\t"
            "kxorw %%k7, %%k7, %%k7\n\t"
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
    if (selene_tier_supported(SELENE_TIER_AVX2)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
#endif
    __asm__ __volatile__(
        "pxor %%xmm0, %%xmm0\n\t"
        "pxor %%xmm1, %%xmm1\n\t"
        "pxor %%xmm2, %%xmm2\n\t"
        "pxor %%xmm3, %%xmm3\n\t"
        "pxor %%xmm4, %%xmm4\n\t"
        "pxor %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
        "pxor %%xmm6, %%xmm6\n\t"
        "pxor %%xmm7, %%xmm7\n\t"
        "pxor %%xmm8, %%xmm8\n\t"
        "pxor %%xmm9, %%xmm9\n\t"
        "pxor %%xmm10, %%xmm10\n\t"
        "pxor %%xmm11, %%xmm11\n\t"
        "pxor %%xmm12, %%xmm12\n\t"
        "pxor %%xmm13, %%xmm13\n\t"
        "pxor %%xmm14, %%xmm14\n\t"
        "pxor %%xmm15, %%xmm15\n\t"
        "xorl %%esi, %%esi\n\t"
        "xorl %%edi, %%edi\n\t"
#endif
        "xorl %%ecx, %%ecx\n\t"
        "xorl %%edx, %%edx\n\t"
        "xorl %%r8d, %%r8d\n\t"
        "xorl %%r9d, %%r9d\n\t"
        "xorl %%r10d, %%r10d\n\t"
        "xorl %%r11d, %%r11d"
        :
        :
        : "rcx", "rdx", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
          "rsi", "rdi",
          "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
          "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
          "cc", "memory");
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#if !defined(SELENE_FORCE_PORTABLE) && !defined(SELENE_PUREC_ONLY) && (defined(__ARM_NEON) || defined(_M_ARM64))
    if (selene_tier_supported(SELENE_TIER_ARM64)) {
        __asm__ __volatile__(
            "eor v0.16b, v0.16b, v0.16b\n\t"
            "eor v1.16b, v1.16b, v1.16b\n\t"
            "eor v2.16b, v2.16b, v2.16b\n\t"
            "eor v3.16b, v3.16b, v3.16b\n\t"
            "eor v4.16b, v4.16b, v4.16b\n\t"
            "eor v5.16b, v5.16b, v5.16b\n\t"
            "eor v6.16b, v6.16b, v6.16b\n\t"
            "eor v7.16b, v7.16b, v7.16b\n\t"
            "ins v8.d[1], xzr\n\t"
            "ins v9.d[1], xzr\n\t"
            "ins v10.d[1], xzr\n\t"
            "ins v11.d[1], xzr\n\t"
            "ins v12.d[1], xzr\n\t"
            "ins v13.d[1], xzr\n\t"
            "ins v14.d[1], xzr\n\t"
            "ins v15.d[1], xzr\n\t"
            "eor v16.16b, v16.16b, v16.16b\n\t"
            "eor v17.16b, v17.16b, v17.16b\n\t"
            "eor v18.16b, v18.16b, v18.16b\n\t"
            "eor v19.16b, v19.16b, v19.16b\n\t"
            "eor v20.16b, v20.16b, v20.16b\n\t"
            "eor v21.16b, v21.16b, v21.16b\n\t"
            "eor v22.16b, v22.16b, v22.16b\n\t"
            "eor v23.16b, v23.16b, v23.16b\n\t"
            "eor v24.16b, v24.16b, v24.16b\n\t"
            "eor v25.16b, v25.16b, v25.16b\n\t"
            "eor v26.16b, v26.16b, v26.16b\n\t"
            "eor v27.16b, v27.16b, v27.16b\n\t"
            "eor v28.16b, v28.16b, v28.16b\n\t"
            "eor v29.16b, v29.16b, v29.16b\n\t"
            "eor v30.16b, v30.16b, v30.16b\n\t"
            "eor v31.16b, v31.16b, v31.16b"
            :
            :
            : "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
              "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23",
              "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
              "memory");
    }
#endif
    __asm__ __volatile__(
        "mov x1, xzr\n\t"
        "mov x2, xzr\n\t"
        "mov x3, xzr\n\t"
        "mov x4, xzr\n\t"
        "mov x5, xzr\n\t"
        "mov x6, xzr\n\t"
        "mov x7, xzr\n\t"
        "mov x8, xzr\n\t"
        "mov x9, xzr\n\t"
        "mov x10, xzr\n\t"
        "mov x11, xzr\n\t"
        "mov x12, xzr\n\t"
        "mov x13, xzr\n\t"
        "mov x14, xzr\n\t"
        "mov x15, xzr\n\t"
        "mov x16, xzr\n\t"
        "mov x17, xzr"
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
        "\n\tmov x18, xzr"
#endif
        :
        :
        : "x1", "x2", "x3", "x4", "x5", "x6", "x7", "x8",
          "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17",
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
          "x18",
#endif
          "memory");
#else
    selene_compiler_barrier();
#endif
}

/* =========================================================================
 * Incremental FIPS 202 SHAKE256 Context & Scratch Arena
 * ========================================================================= */

typedef struct {
    uint64_t st[25];
    uint8_t buf[SELENE_SHAKE256_RATE];
    size_t pos;
    int squeezing;
} selene_shake256_ctx;

/* Unified KEM scratch workspace (cvp_work[512] is 64-byte aligned at offset 0). */
typedef struct {
    SELENE_ALIGN64 int32_t cvp_work[512];
    SELENE_ALIGN64 uint64_t states_x4[25][4];
    selene_shake256_ctx xof;
    int32_t cvp_best_x[24];
    int32_t cvp_y[24];
    int16_t poly_vec1[SELENE5_K][SELENE_N];
    int16_t poly_vec2[SELENE5_K][SELENE_N];
    int16_t poly1[SELENE_N];
    int16_t poly2[SELENE_N];
    int16_t poly3[SELENE_N];
    int16_t m_enc[SELENE_V_COEFFS];
    uint16_t u_comp[SELENE_N];
    uint16_t v_comp[SELENE_V_COEFFS];
    uint16_t w_vec[SELENE_V_COEFFS];
    uint16_t w_block[24];
    uint16_t enc_block[24];
    uint8_t cbd_bufs[4][144];
    uint8_t g_buf[64];
    uint8_t kr_buf[64];
    uint8_t ss_ok[SELENE_SHARED_SECRET_SIZE];
    uint8_t ss_rej[SELENE_SHARED_SECRET_SIZE];
    uint8_t msg_buf[SELENE_MESSAGE_SIZE];
    uint8_t ct_prime[SELENE5_CIPHERTEXT_SIZE];
} selene_scratch_t;

SELENE_INTERNAL void selene_shake256_init(selene_shake256_ctx *ctx);
SELENE_INTERNAL void selene_shake256_absorb(selene_shake256_ctx *ctx, const uint8_t *in, size_t in_len);
SELENE_INTERNAL void selene_shake256_squeeze(selene_shake256_ctx *ctx, uint8_t *out, size_t out_len);
SELENE_INTERNAL void selene_shake256(uint8_t *out, size_t out_len, const uint8_t *in, size_t in_len);
SELENE_INTERNAL void selene_wipe_c_stack(void);

/* =========================================================================
 * Portable Reference Kernels (selene_purec.c)
 * ========================================================================= */

SELENE_INTERNAL void selene_keccak_f1600_purec(uint64_t state[25]);
SELENE_INTERNAL void selene_keccak_f1600_x4_purec(uint64_t states[25][4]);
SELENE_INTERNAL void selene_keccak_f1600_x2_purec(uint64_t states[25][2]);
SELENE_INTERNAL void selene_ntt288_purec(int16_t dst[288], const int16_t src[288]);
SELENE_INTERNAL void selene_intt288_purec(int16_t dst[288], const int16_t src[288]);
SELENE_INTERNAL void selene_poly_mul_acc_purec(int16_t acc[288], const int16_t a[288], const int16_t b[288]);
SELENE_INTERNAL void selene_poly_add_purec(int16_t dst[288], const int16_t b[288]);
SELENE_INTERNAL void selene_cbd2_purec(int16_t dst[288], const uint8_t buf[144]);
SELENE_INTERNAL void selene_pack_poly12_purec(uint8_t dst[432], const int16_t poly[288]);
SELENE_INTERNAL uint32_t selene_unpack_poly12_strict_purec(int16_t dst[288], const uint8_t src[432]);
SELENE_INTERNAL void selene_leech_cvp24_core_purec(const uint16_t w[24], int32_t cvp_work[512]);

/* =========================================================================
 * Architecture Dispatch Entrypoints (selene_{amd64,arm64,other}.c)
 * ========================================================================= */

SELENE_INTERNAL void selene_dispatch_keccak_f1600(uint64_t state[25]);
SELENE_INTERNAL void selene_dispatch_keccak_f1600_x4(uint64_t states[25][4]);
SELENE_INTERNAL void selene_dispatch_keccak_f1600_x2(uint64_t states[25][2]);
SELENE_INTERNAL void selene_dispatch_ntt288(int16_t dst[288], const int16_t src[288]);
SELENE_INTERNAL void selene_dispatch_intt288(int16_t dst[288], const int16_t src[288]);
SELENE_INTERNAL void selene_dispatch_poly_mul_acc(int16_t acc[288], const int16_t a[288], const int16_t b[288]);
SELENE_INTERNAL void selene_dispatch_poly_add(int16_t dst[288], const int16_t b[288]);
SELENE_INTERNAL void selene_dispatch_cbd2(int16_t dst[288], const uint8_t buf[144]);
SELENE_INTERNAL void selene_dispatch_pack_poly12(uint8_t dst[432], const int16_t poly[288]);
SELENE_INTERNAL uint32_t selene_dispatch_unpack_poly12_strict(int16_t dst[288], const uint8_t src[432]);
SELENE_INTERNAL void selene_dispatch_leech_cvp24_core(const uint16_t w[24], int32_t cvp_work[512]);

#endif /* SELENE_INTERNAL_H */
