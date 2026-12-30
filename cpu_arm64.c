/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if !defined(SELENE_PUREC_ONLY) && !defined(SELENE_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))

#if defined(__linux__)
#include <sys/auxv.h>
#ifndef AT_HWCAP
#define AT_HWCAP 16
#endif
#ifndef HWCAP_ASIMD
#define HWCAP_ASIMD (1UL << 1U)
#endif
#endif

static int g_arm64_feat_mask = -1;

static uint32_t get_arm64_feat_mask(void) {
    int cached;
    uint32_t m = 0U;
#if defined(__GNUC__) || defined(__clang__)
    cached = __atomic_load_n(&g_arm64_feat_mask, __ATOMIC_RELAXED);
#else
    cached = g_arm64_feat_mask;
#endif
    if (cached >= 0) {
        return (uint32_t)cached;
    }
#if defined(__linux__)
    {
        unsigned long hwcap = getauxval(AT_HWCAP);
        if ((hwcap & HWCAP_ASIMD) != 0UL) {
            m |= (1U << 0U);
        }
    }
#elif defined(_WIN32) || defined(__APPLE__) || defined(__FreeBSD__) || \
      defined(__OpenBSD__) || defined(__NetBSD__) || defined(__ARM_NEON) || defined(__ARM_NEON__)
    m |= (1U << 0U);
#endif
#if defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(&g_arm64_feat_mask, (int)m, __ATOMIC_RELAXED);
#else
    g_arm64_feat_mask = (int)m;
#endif
    return m;
}

bool selene_cpu_has_arm64_neon(void) {
    return (get_arm64_feat_mask() & (1U << 0U)) != 0U;
}

selene_tier_t selene_detect_hardware_tier(void) {
    if (selene_cpu_has_arm64_neon()) {
        return SELENE_TIER_ARM64;
    }
    return SELENE_TIER_PUREC;
}

bool selene_check_tier_supported(selene_tier_t tier) {
    if (tier == SELENE_TIER_PUREC) {
        return true;
    }
    if (tier == SELENE_TIER_ARM64) {
        return selene_cpu_has_arm64_neon();
    }
    return false;
}

bool selene_cpu_has_avx2(void) {
    return false;
}

bool selene_cpu_has_avx512(void) {
    return false;
}

#else
typedef int selene_cpu_arm64_unused_t;
#endif
