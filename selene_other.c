/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"

#if defined(SELENE_PUREC_ONLY) || defined(SELENE_FORCE_PORTABLE) || \
    (!defined(__x86_64__) && !defined(_M_X64) && !defined(__aarch64__) && !defined(__arm64__) && !defined(_M_ARM64))

void selene_dispatch_keccak_f1600(uint64_t state[25]) {
    selene_keccak_f1600_purec(state);
}

void selene_dispatch_keccak_f1600_x4(uint64_t states[25][4]) {
    selene_keccak_f1600_x4_purec(states);
}

void selene_dispatch_keccak_f1600_x2(uint64_t states[25][2]) {
    selene_keccak_f1600_x2_purec(states);
}

void selene_dispatch_ntt288(int16_t dst[288], const int16_t src[288]) {
    selene_ntt288_purec(dst, src);
}

void selene_dispatch_intt288(int16_t dst[288], const int16_t src[288]) {
    selene_intt288_purec(dst, src);
}

void selene_dispatch_poly_mul_acc(int16_t acc[288], const int16_t a[288], const int16_t b[288]) {
    selene_poly_mul_acc_purec(acc, a, b);
}

void selene_dispatch_poly_add(int16_t dst[288], const int16_t b[288]) {
    selene_poly_add_purec(dst, b);
}

void selene_dispatch_cbd2(int16_t dst[288], const uint8_t buf[144]) {
    selene_cbd2_purec(dst, buf);
}

void selene_dispatch_pack_poly12(uint8_t dst[432], const int16_t poly[288]) {
    selene_pack_poly12_purec(dst, poly);
}

uint32_t selene_dispatch_unpack_poly12_strict(int16_t dst[288], const uint8_t src[432]) {
    return selene_unpack_poly12_strict_purec(dst, src);
}

void selene_dispatch_leech_cvp24_core(const uint16_t w[24], int32_t cvp_work[512]) {
    selene_leech_cvp24_core_purec(w, cvp_work);
}

#else
typedef int selene_other_unused_t;
#endif
