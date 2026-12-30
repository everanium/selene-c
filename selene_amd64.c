/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if !defined(SELENE_PUREC_ONLY) && !defined(SELENE_FORCE_PORTABLE) && \
    (defined(__x86_64__) || defined(_M_X64))

/* =========================================================================
 * External Assembly Kernels (selene_amd64.S / msvc/selene_amd64.asm)
 * ========================================================================= */

extern void selene_keccak_f1600_avx512(uint64_t state[25]) SELENE_INTERNAL;
extern void selene_keccak_f1600_avx2(uint64_t state[25]) SELENE_INTERNAL;
extern void selene_keccak_f1600_x4_avx512(uint64_t states[25][4]) SELENE_INTERNAL;
extern void selene_keccak_f1600_x4_avx2(uint64_t states[25][4]) SELENE_INTERNAL;

extern void selene_ntt288_avx512(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;
extern void selene_ntt288_avx2(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;
extern void selene_intt288_avx512(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;
extern void selene_intt288_avx2(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;

extern void selene_poly_mul_acc_avx512(int16_t acc[288], const int16_t a[288], const int16_t b[288]) SELENE_INTERNAL;
extern void selene_poly_mul_acc_avx2(int16_t acc[288], const int16_t a[288], const int16_t b[288]) SELENE_INTERNAL;
extern void selene_poly_add_avx512(int16_t dst[288], const int16_t b[288]) SELENE_INTERNAL;
extern void selene_poly_add_avx2(int16_t dst[288], const int16_t b[288]) SELENE_INTERNAL;

extern void selene_cbd2_avx512(int16_t dst[288], const uint8_t buf[144]) SELENE_INTERNAL;
extern void selene_cbd2_avx2(int16_t dst[288], const uint8_t buf[144]) SELENE_INTERNAL;
extern void selene_pack_poly12_avx512(uint8_t dst[432], const int16_t poly[288]) SELENE_INTERNAL;
extern void selene_pack_poly12_avx2(uint8_t dst[432], const int16_t poly[288]) SELENE_INTERNAL;

extern uint32_t selene_unpack_poly12_strict_avx512(int16_t dst[288], const uint8_t src[432]) SELENE_INTERNAL;
extern uint32_t selene_unpack_poly12_strict_avx2(int16_t dst[288], const uint8_t src[432]) SELENE_INTERNAL;

extern void selene_leech_cvp24_core_avx512(const uint16_t w[24], int32_t cvp_work[512]) SELENE_INTERNAL;
extern void selene_leech_cvp24_core_avx2(const uint16_t w[24], int32_t cvp_work[512]) SELENE_INTERNAL;

/* =========================================================================
 * Runtime ISA Tier Dispatchers
 * ========================================================================= */

void selene_dispatch_keccak_f1600(uint64_t state[25]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_keccak_f1600_avx512(state);
        SELENE_MSAN_UNPOISON(state, 25U * sizeof(uint64_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_keccak_f1600_avx2(state);
        SELENE_MSAN_UNPOISON(state, 25U * sizeof(uint64_t));
        return;
    }
    selene_keccak_f1600_purec(state);
}

void selene_dispatch_keccak_f1600_x4(uint64_t states[25][4]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_keccak_f1600_x4_avx512(states);
        SELENE_MSAN_UNPOISON(states, (size_t)25U * 4U * sizeof(uint64_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_keccak_f1600_x4_avx2(states);
        SELENE_MSAN_UNPOISON(states, (size_t)25U * 4U * sizeof(uint64_t));
        return;
    }
    selene_keccak_f1600_x4_purec(states);
}

void selene_dispatch_keccak_f1600_x2(uint64_t states[25][2]) {
    selene_keccak_f1600_x2_purec(states);
}

void selene_dispatch_ntt288(int16_t dst[288], const int16_t src[288]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_ntt288_avx512(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_ntt288_avx2(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_ntt288_purec(dst, src);
}

void selene_dispatch_intt288(int16_t dst[288], const int16_t src[288]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_intt288_avx512(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_intt288_avx2(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_intt288_purec(dst, src);
}

void selene_dispatch_poly_mul_acc(int16_t acc[288], const int16_t a[288], const int16_t b[288]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_poly_mul_acc_avx512(acc, a, b);
        SELENE_MSAN_UNPOISON(acc, 288U * sizeof(int16_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_poly_mul_acc_avx2(acc, a, b);
        SELENE_MSAN_UNPOISON(acc, 288U * sizeof(int16_t));
        return;
    }
    selene_poly_mul_acc_purec(acc, a, b);
}

void selene_dispatch_poly_add(int16_t dst[288], const int16_t b[288]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_poly_add_avx512(dst, b);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_poly_add_avx2(dst, b);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_poly_add_purec(dst, b);
}

void selene_dispatch_cbd2(int16_t dst[288], const uint8_t buf[144]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_cbd2_avx512(dst, buf);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_cbd2_avx2(dst, buf);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_cbd2_purec(dst, buf);
}

void selene_dispatch_pack_poly12(uint8_t dst[432], const int16_t poly[288]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_pack_poly12_avx512(dst, poly);
        SELENE_MSAN_UNPOISON(dst, 432U);
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_pack_poly12_avx2(dst, poly);
        SELENE_MSAN_UNPOISON(dst, 432U);
        return;
    }
    selene_pack_poly12_purec(dst, poly);
}

uint32_t selene_dispatch_unpack_poly12_strict(int16_t dst[288], const uint8_t src[432]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        uint32_t bad = selene_unpack_poly12_strict_avx512(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        SELENE_MSAN_UNPOISON(&bad, sizeof(bad));
        return bad;
    }
    if (tier == SELENE_TIER_AVX2) {
        uint32_t bad = selene_unpack_poly12_strict_avx2(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        SELENE_MSAN_UNPOISON(&bad, sizeof(bad));
        return bad;
    }
    return selene_unpack_poly12_strict_purec(dst, src);
}

void selene_dispatch_leech_cvp24_core(const uint16_t w[24], int32_t cvp_work[512]) {
    selene_tier_t tier = selene_active_tier();
    if (tier == SELENE_TIER_AVX512) {
        selene_leech_cvp24_core_avx512(w, cvp_work);
        SELENE_MSAN_UNPOISON(cvp_work, 512U * sizeof(int32_t));
        return;
    }
    if (tier == SELENE_TIER_AVX2) {
        selene_leech_cvp24_core_avx2(w, cvp_work);
        SELENE_MSAN_UNPOISON(cvp_work, 512U * sizeof(int32_t));
        return;
    }
    selene_leech_cvp24_core_purec(w, cvp_work);
}

#else
typedef int selene_amd64_unused_t;
#endif
