/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if !defined(SELENE_PUREC_ONLY) && !defined(SELENE_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))

/* =========================================================================
 * External Assembly Kernels (selene_arm64.S / msvc/selene_arm64.asm)
 * ========================================================================= */

extern void selene_keccak_f1600_arm64(uint64_t state[25]) SELENE_INTERNAL;
extern void selene_keccak_f1600_x2_arm64(uint64_t states[25][2]) SELENE_INTERNAL;
extern void selene_ntt288_arm64(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;
extern void selene_intt288_arm64(int16_t dst[288], const int16_t src[288]) SELENE_INTERNAL;
extern void selene_poly_mul_acc_arm64(int16_t acc[288], const int16_t a[288], const int16_t b[288]) SELENE_INTERNAL;
extern void selene_poly_add_arm64(int16_t dst[288], const int16_t b[288]) SELENE_INTERNAL;
extern void selene_cbd2_arm64(int16_t dst[288], const uint8_t buf[144]) SELENE_INTERNAL;
extern void selene_pack_poly12_arm64(uint8_t dst[432], const int16_t poly[288]) SELENE_INTERNAL;
extern uint32_t selene_unpack_poly12_strict_arm64(int16_t dst[288], const uint8_t src[432]) SELENE_INTERNAL;
extern void selene_leech_cvp24_core_arm64(const uint16_t w[24], int32_t cvp_work[512]) SELENE_INTERNAL;

/* =========================================================================
 * Runtime ISA Tier Dispatchers
 * ========================================================================= */

void selene_dispatch_keccak_f1600(uint64_t state[25]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_keccak_f1600_arm64(state);
        SELENE_MSAN_UNPOISON(state, 25U * sizeof(uint64_t));
        return;
    }
    selene_keccak_f1600_purec(state);
}

void selene_dispatch_keccak_f1600_x2(uint64_t states[25][2]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_keccak_f1600_x2_arm64(states);
        SELENE_MSAN_UNPOISON(states, 25U * 2U * sizeof(uint64_t));
        return;
    }
    selene_keccak_f1600_x2_purec(states);
}

void selene_dispatch_keccak_f1600_x4(uint64_t states[25][4]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        SELENE_ALIGN64 uint64_t s0[25][2];
        SELENE_ALIGN64 uint64_t s1[25][2];
        size_t i;
        for (i = 0U; i < 25U; i++) {
            s0[i][0] = states[i][0];
            s0[i][1] = states[i][1];
            s1[i][0] = states[i][2];
            s1[i][1] = states[i][3];
        }
        selene_keccak_f1600_x2_arm64(s0);
        selene_keccak_f1600_x2_arm64(s1);
        SELENE_MSAN_UNPOISON(s0, sizeof(s0));
        SELENE_MSAN_UNPOISON(s1, sizeof(s1));
        for (i = 0U; i < 25U; i++) {
            states[i][0] = s0[i][0];
            states[i][1] = s0[i][1];
            states[i][2] = s1[i][0];
            states[i][3] = s1[i][1];
        }
        selene_secure_wipe(s0, sizeof(s0));
        selene_secure_wipe(s1, sizeof(s1));
        return;
    }
    selene_keccak_f1600_x4_purec(states);
}

void selene_dispatch_ntt288(int16_t dst[288], const int16_t src[288]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_ntt288_arm64(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_ntt288_purec(dst, src);
}

void selene_dispatch_intt288(int16_t dst[288], const int16_t src[288]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_intt288_arm64(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_intt288_purec(dst, src);
}

void selene_dispatch_poly_mul_acc(int16_t acc[288], const int16_t a[288], const int16_t b[288]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_poly_mul_acc_arm64(acc, a, b);
        SELENE_MSAN_UNPOISON(acc, 288U * sizeof(int16_t));
        return;
    }
    selene_poly_mul_acc_purec(acc, a, b);
}

void selene_dispatch_poly_add(int16_t dst[288], const int16_t b[288]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_poly_add_arm64(dst, b);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_poly_add_purec(dst, b);
}

void selene_dispatch_cbd2(int16_t dst[288], const uint8_t buf[144]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_cbd2_arm64(dst, buf);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        return;
    }
    selene_cbd2_purec(dst, buf);
}

void selene_dispatch_pack_poly12(uint8_t dst[432], const int16_t poly[288]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_pack_poly12_arm64(dst, poly);
        SELENE_MSAN_UNPOISON(dst, 432U);
        return;
    }
    selene_pack_poly12_purec(dst, poly);
}

uint32_t selene_dispatch_unpack_poly12_strict(int16_t dst[288], const uint8_t src[432]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        uint32_t bad = selene_unpack_poly12_strict_arm64(dst, src);
        SELENE_MSAN_UNPOISON(dst, 288U * sizeof(int16_t));
        SELENE_MSAN_UNPOISON(&bad, sizeof(bad));
        return bad;
    }
    return selene_unpack_poly12_strict_purec(dst, src);
}

void selene_dispatch_leech_cvp24_core(const uint16_t w[24], int32_t cvp_work[512]) {
    if (selene_active_tier() == SELENE_TIER_ARM64) {
        selene_leech_cvp24_core_arm64(w, cvp_work);
        SELENE_MSAN_UNPOISON(cvp_work, 512U * sizeof(int32_t));
        return;
    }
    selene_leech_cvp24_core_purec(w, cvp_work);
}

#else
typedef int selene_arm64_unused_t;
#endif
