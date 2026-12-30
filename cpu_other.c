/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if defined(SELENE_PUREC_ONLY) || defined(SELENE_FORCE_PORTABLE) || \
    (!defined(__x86_64__) && !defined(_M_X64) && !defined(__aarch64__) && !defined(__arm64__) && !defined(_M_ARM64))

selene_tier_t selene_detect_hardware_tier(void) {
    return SELENE_TIER_PUREC;
}

bool selene_check_tier_supported(selene_tier_t tier) {
    return tier == SELENE_TIER_PUREC;
}

bool selene_cpu_has_avx2(void) {
    return false;
}

bool selene_cpu_has_avx512(void) {
    return false;
}

bool selene_cpu_has_arm64_neon(void) {
    return false;
}

#else
typedef int selene_cpu_other_unused_t;
#endif
