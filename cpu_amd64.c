/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if !defined(SELENE_PUREC_ONLY) && !defined(SELENE_FORCE_PORTABLE) && \
    (defined(__x86_64__) || defined(_M_X64))

#if defined(_MSC_VER)
#include <intrin.h>
#endif

#if defined(__APPLE__)
#include <sys/sysctl.h>
#endif

static void cpuid_count(uint32_t leaf, uint32_t subleaf,
                        uint32_t *eax, uint32_t *ebx,
                        uint32_t *ecx, uint32_t *edx) {
#if defined(_MSC_VER)
    int regs[4];
    __cpuidex(regs, (int)leaf, (int)subleaf);
    *eax = (uint32_t)regs[0];
    *ebx = (uint32_t)regs[1];
    *ecx = (uint32_t)regs[2];
    *edx = (uint32_t)regs[3];
#else
    *eax = 0U;
    *ebx = 0U;
    *ecx = 0U;
    *edx = 0U;
    __asm__ __volatile__(
        "cpuid"
        : "=a"(*eax), "=b"(*ebx), "=c"(*ecx), "=d"(*edx)
        : "a"(leaf), "c"(subleaf));
#endif
}

static uint64_t xgetbv_xcr0(void) {
#if defined(_MSC_VER)
    return _xgetbv(0);
#else
    uint32_t eax, edx;
    __asm__ __volatile__(
        ".byte 0x0f, 0x01, 0xd0" /* xgetbv */
        : "=a"(eax), "=d"(edx)
        : "c"(0U));
    return ((uint64_t)edx << 32U) | (uint64_t)eax;
#endif
}

typedef struct {
    bool has_avx2;
    bool has_avx512;
} x86_selene_features_t;

static int g_x86_feat_mask = -1;

static uint32_t compute_x86_selene_feature_mask(void) {
    uint32_t mask = 0U;
    uint32_t max_leaf = 0U, eax = 0U, ebx = 0U, ecx = 0U, edx = 0U;

    cpuid_count(0U, 0U, &max_leaf, &ebx, &ecx, &edx);
    if (max_leaf < 1U) {
        return mask;
    }

    cpuid_count(1U, 0U, &eax, &ebx, &ecx, &edx);
    {
        bool sse41 = (ecx & (1U << 19U)) != 0U;
        bool osxsave = (ecx & (1U << 27U)) != 0U;
        bool avx = (ecx & (1U << 28U)) != 0U;

        if (!osxsave || !avx || !sse41) {
            return mask;
        }
    }

    {
        uint64_t xcr0 = xgetbv_xcr0();
        bool os_avx = (xcr0 & 0x06ULL) == 0x06ULL;
        bool os_avx512 = (xcr0 & 0xE6ULL) == 0xE6ULL;
        bool bmi1, avx2, avx512_isa;
        uint32_t avx512_ebx_mask;

        if (!os_avx || max_leaf < 7U) {
            return mask;
        }

        cpuid_count(7U, 0U, &eax, &ebx, &ecx, &edx);
        bmi1 = (ebx & (1U << 3U)) != 0U;
        avx2 = (ebx & (1U << 5U)) != 0U;
        if (avx2 && bmi1) {
            mask |= (1U << 0U); /* SELENE_TIER_AVX2 */
        }

#if defined(__APPLE__)
        if (!os_avx512 && os_avx) {
            int avx512f = 0;
            size_t len = sizeof(avx512f);
            if (sysctlbyname("hw.optional.avx512f", &avx512f, &len, NULL, 0) == 0 && avx512f == 1) {
                os_avx512 = true;
            }
        }
#endif
        avx512_ebx_mask = (1U << 16U) | (1U << 17U) | (1U << 30U) | (1U << 31U);
        avx512_isa = (ebx & avx512_ebx_mask) == avx512_ebx_mask;

        if (avx2 && bmi1 && os_avx512 && avx512_isa) {
            mask |= (1U << 1U); /* SELENE_TIER_AVX512 */
        }
    }

    return mask;
}

static x86_selene_features_t query_x86_selene_features(void) {
    int cached;
    uint32_t m;
    x86_selene_features_t feat;
#if defined(__GNUC__) || defined(__clang__)
    cached = __atomic_load_n(&g_x86_feat_mask, __ATOMIC_RELAXED);
#else
    cached = g_x86_feat_mask;
#endif
    if (cached < 0) {
        m = compute_x86_selene_feature_mask();
#if defined(__GNUC__) || defined(__clang__)
        __atomic_store_n(&g_x86_feat_mask, (int)m, __ATOMIC_RELAXED);
#else
        g_x86_feat_mask = (int)m;
#endif
    } else {
        m = (uint32_t)cached;
    }
    feat.has_avx2 = (m & (1U << 0U)) != 0U;
    feat.has_avx512 = (m & (1U << 1U)) != 0U;
    return feat;
}

selene_tier_t selene_detect_hardware_tier(void) {
    x86_selene_features_t feat = query_x86_selene_features();
    if (feat.has_avx512) {
        return SELENE_TIER_AVX512;
    }
    if (feat.has_avx2) {
        return SELENE_TIER_AVX2;
    }
    return SELENE_TIER_PUREC;
}

bool selene_check_tier_supported(selene_tier_t tier) {
    x86_selene_features_t feat = query_x86_selene_features();
    switch (tier) {
        case SELENE_TIER_PUREC:
            return true;
        case SELENE_TIER_AVX2:
            return feat.has_avx2;
        case SELENE_TIER_AVX512:
            return feat.has_avx512;
        case SELENE_TIER_ARM64:
        case SELENE_TIER_AUTO:
        default:
            return false;
    }
}

bool selene_cpu_has_avx2(void) {
    return query_x86_selene_features().has_avx2;
}

bool selene_cpu_has_avx512(void) {
    return query_x86_selene_features().has_avx512;
}

bool selene_cpu_has_arm64_neon(void) {
    return false;
}

#else
typedef int selene_cpu_amd64_unused_t;
#endif
