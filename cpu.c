/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "selene_internal.h"
#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

/* selene_g_active_tier holds active selene_tier_t (0 until lazy/early init completes). */
#if defined(_MSC_VER)
volatile long selene_g_active_tier = 0L;
#elif defined(__GNUC__) || defined(__clang__)
int selene_g_active_tier = 0;
#else
volatile int selene_g_active_tier = 0;
#endif
static int g_active_tier_init_done = 0;
static int g_hw_tier = -2;

static int atomic_load_int(const int *p) {
#if defined(__GNUC__) || defined(__clang__)
    return __atomic_load_n(p, __ATOMIC_ACQUIRE);
#elif defined(_WIN32)
    return (int)InterlockedCompareExchange((volatile LONG *)(uintptr_t)p, 0L, 0L);
#else
    return *(const volatile int *)p;
#endif
}

static void atomic_store_int(int *p, int v) {
#if defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(p, v, __ATOMIC_RELEASE);
#elif defined(_WIN32)
    (void)InterlockedExchange((volatile LONG *)p, (LONG)v);
#else
    *(volatile int *)p = v;
#endif
}

static void atomic_store_active_tier(int v) {
#if defined(_MSC_VER)
    (void)InterlockedExchange((volatile LONG *)&selene_g_active_tier, (LONG)v);
#elif defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(&selene_g_active_tier, v, __ATOMIC_RELEASE);
#elif defined(_WIN32)
    (void)InterlockedExchange((volatile LONG *)&selene_g_active_tier, (LONG)v);
#else
    selene_g_active_tier = v;
#endif
}

static bool parse_tier_name(const char *name, selene_tier_t *out) {
    char buf[32];
    size_t pos = 0U, len = 0U;
    if (name == NULL) {
        return false;
    }
    while (name[pos] == ' ' || name[pos] == '\t' || name[pos] == '\r' || name[pos] == '\n') {
        pos++;
    }
    while (name[pos] != '\0' && name[pos] != ' ' && name[pos] != '\t' &&
           name[pos] != '\r' && name[pos] != '\n') {
        char c = name[pos++];
        if (len + 1U >= sizeof(buf)) {
            return false;
        }
        if (c >= 'A' && c <= 'Z') {
            c = (char)(c - 'A' + 'a');
        }
        buf[len++] = c;
    }
    while (name[pos] == ' ' || name[pos] == '\t' || name[pos] == '\r' || name[pos] == '\n') {
        pos++;
    }
    if (name[pos] != '\0') {
        return false;
    }
    buf[len] = '\0';

    if (len == 0U || strcmp(buf, "auto") == 0) {
        *out = SELENE_TIER_AUTO;
        return true;
    }
    if (strcmp(buf, "purec") == 0 || strcmp(buf, "purego") == 0 ||
        strcmp(buf, "scalar") == 0 || strcmp(buf, "gpr") == 0) {
        *out = SELENE_TIER_PUREC;
        return true;
    }
    if (strcmp(buf, "avx2") == 0 || strcmp(buf, "vex") == 0) {
        *out = SELENE_TIER_AVX2;
        return true;
    }
    if (strcmp(buf, "avx512") == 0 || strcmp(buf, "evex") == 0) {
        *out = SELENE_TIER_AVX512;
        return true;
    }
    if (strcmp(buf, "arm64") == 0 || strcmp(buf, "neon") == 0 ||
        strcmp(buf, "asimd") == 0 || strcmp(buf, "armcrypto") == 0 ||
        strcmp(buf, "sve") == 0 || strcmp(buf, "sve2") == 0) {
        *out = SELENE_TIER_ARM64;
        return true;
    }
    return false;
}

static const char *get_env_tier_str(void) {
    const char *env = getenv("SELENE_FORCE_TIER");
    if (env != NULL && env[0] != '\0') {
        return env;
    }
    env = getenv("SELENE_TIER");
    if (env != NULL && env[0] != '\0') {
        return env;
    }
    return NULL;
}

static selene_tier_t get_hw_tier(void) {
    int hw = atomic_load_int(&g_hw_tier);
    if (hw < 0) {
        hw = (int)selene_detect_hardware_tier();
        atomic_store_int(&g_hw_tier, hw);
    }
    return (selene_tier_t)hw;
}

static selene_tier_t init_active_tier(void) {
    selene_tier_t hw = get_hw_tier();
    selene_tier_t selected = hw;
    const char *env = get_env_tier_str();
    if (env != NULL) {
        selene_tier_t req = SELENE_TIER_AUTO;
        if (parse_tier_name(env, &req) && req != SELENE_TIER_AUTO &&
            selene_check_tier_supported(req)) {
            selected = req;
        }
    }
    atomic_store_active_tier((int)selected);
    atomic_store_int(&g_active_tier_init_done, 1);
    return selected;
}

const char *selene_version(void) {
    return SELENE_VERSION;
}

selene_tier_t selene_tier_code(void) {
    if (atomic_load_int(&g_active_tier_init_done) == 0) {
        return init_active_tier();
    }
#if defined(_MSC_VER)
    return (selene_tier_t)InterlockedCompareExchange((volatile long *)&selene_g_active_tier, 0, 0);
#elif defined(__GNUC__) || defined(__clang__)
    return (selene_tier_t)__atomic_load_n(&selene_g_active_tier, __ATOMIC_ACQUIRE);
#else
    return (selene_tier_t)selene_g_active_tier;
#endif
}

#if defined(__GNUC__) || defined(__clang__)
__attribute__((constructor))
static void selene_cpu_early_init(void) {
    (void)selene_tier_code();
}
#elif defined(_MSC_VER)
static void __cdecl selene_cpu_early_init(void) {
    (void)selene_tier_code();
}
#pragma section(".CRT$XCU", read)
__declspec(allocate(".CRT$XCU")) static void (__cdecl *p_selene_cpu_early_init)(void) = selene_cpu_early_init;
#endif

const char *selene_tier(void) {
    switch (selene_tier_code()) {
        case SELENE_TIER_AVX512:
            return "avx512";
        case SELENE_TIER_AVX2:
            return "avx2";
        case SELENE_TIER_ARM64:
            return "arm64";
        case SELENE_TIER_PUREC:
        case SELENE_TIER_AUTO:
        default:
            return "purec";
    }
}

bool selene_tier_supported(selene_tier_t tier) {
    if (tier == SELENE_TIER_AUTO || tier == SELENE_TIER_PUREC) {
        return true;
    }
    return selene_check_tier_supported(tier);
}

size_t selene_available_tiers(const char **out, size_t max_out) {
    static const struct {
        selene_tier_t id;
        const char *name;
    } candidates[] = {
        {SELENE_TIER_PUREC, "purec"},
        {SELENE_TIER_AVX2, "avx2"},
        {SELENE_TIER_AVX512, "avx512"},
        {SELENE_TIER_ARM64, "arm64"},
    };
    size_t count = 0U;
    size_t i;
    for (i = 0U; i < sizeof(candidates) / sizeof(candidates[0]); i++) {
        if (selene_tier_supported(candidates[i].id)) {
            if (out != NULL && count < max_out) {
                out[count] = candidates[i].name;
            }
            count++;
        }
    }
    return count;
}

int selene_set_tier_code(selene_tier_t id) {
    (void)get_hw_tier();
    if (id == SELENE_TIER_AUTO) {
        (void)init_active_tier();
        return 0;
    }
    if ((int)id < (int)SELENE_TIER_PUREC || (int)id > (int)SELENE_TIER_ARM64) {
        return -1;
    }
    if (!selene_tier_supported(id)) {
        return -1;
    }
    atomic_store_active_tier((int)id);
    atomic_store_int(&g_active_tier_init_done, 1);
    return 0;
}

int selene_set_tier(const char *name) {
    selene_tier_t tier = SELENE_TIER_AUTO;
    if (!parse_tier_name(name, &tier)) {
        return -1;
    }
    return selene_set_tier_code(tier);
}

bool selene_use_hardware_acceleration(void) {
    return (get_hw_tier() != SELENE_TIER_PUREC) && (selene_tier_code() != SELENE_TIER_PUREC);
}

void selene_zeroize(void *ptr, size_t len) {
    if (ptr == NULL || len == 0U) {
        return;
    }
#if defined(_WIN32)
    SecureZeroMemory(ptr, len);
#endif
    selene_secure_wipe(ptr, len);
    selene_clobber_scratch_regs();
}

static SELENE_NOINLINE uint32_t selftest_selene_primitives(void) {
    static const uint8_t msg_abc[3] = {0x61U, 0x62U, 0x63U};
    static const uint8_t shake256_abc_exp[32] = {
        0x48U, 0x33U, 0x66U, 0x60U, 0x13U, 0x60U, 0xa8U, 0x77U,
        0x1cU, 0x68U, 0x63U, 0x08U, 0x0cU, 0xc4U, 0x11U, 0x4dU,
        0x8dU, 0xb4U, 0x45U, 0x30U, 0xf8U, 0xf1U, 0xe1U, 0xeeU,
        0x4fU, 0x94U, 0xeaU, 0x37U, 0xe7U, 0x8bU, 0x57U, 0x39U
    };
    static const uint8_t kat1_dk_seed[64] = {
        0x05U, 0x12U, 0x1fU, 0x2cU, 0x39U, 0x46U, 0x53U, 0x60U,
        0x6dU, 0x7aU, 0x87U, 0x94U, 0xa1U, 0xaeU, 0xbbU, 0xc8U,
        0xd5U, 0xe2U, 0xefU, 0xfcU, 0x09U, 0x16U, 0x23U, 0x30U,
        0x3dU, 0x4aU, 0x57U, 0x64U, 0x71U, 0x7eU, 0x8bU, 0x98U,
        0xa5U, 0xb2U, 0xbfU, 0xccU, 0xd9U, 0xe6U, 0xf3U, 0x00U,
        0x0dU, 0x1aU, 0x27U, 0x34U, 0x41U, 0x4eU, 0x5bU, 0x68U,
        0x75U, 0x82U, 0x8fU, 0x9cU, 0xa9U, 0xb6U, 0xc3U, 0xd0U,
        0xddU, 0xeaU, 0xf7U, 0x04U, 0x11U, 0x1eU, 0x2bU, 0x38U
    };
    static const uint8_t kat1_coins[33] = {
        0x10U, 0x21U, 0x32U, 0x43U, 0x54U, 0x65U, 0x76U, 0x87U,
        0x98U, 0xa9U, 0xbaU, 0xcbU, 0xdcU, 0xedU, 0xfeU, 0x0fU,
        0x20U, 0x31U, 0x42U, 0x53U, 0x64U, 0x75U, 0x86U, 0x97U,
        0xa8U, 0xb9U, 0xcaU, 0xdbU, 0xecU, 0xfdU, 0x0eU, 0x1fU,
        0x30U
    };
    static const uint8_t kat1_ss_exp[32] = {
        0x24U, 0x16U, 0x85U, 0xd2U, 0x3eU, 0xc6U, 0x1bU, 0xa0U,
        0x22U, 0xfcU, 0x05U, 0xd4U, 0x8fU, 0x9eU, 0x0cU, 0x3cU,
        0x58U, 0x31U, 0x2fU, 0xaaU, 0x35U, 0x25U, 0x0cU, 0x1cU,
        0xccU, 0x85U, 0xe2U, 0x8dU, 0x59U, 0x11U, 0xf1U, 0x00U
    };
    static const uint8_t kat1_rej_u0_exp[32] = {
        0x54U, 0xf2U, 0x59U, 0x3cU, 0xb3U, 0x62U, 0xf0U, 0x8aU,
        0x2cU, 0xf9U, 0x11U, 0xbeU, 0xeaU, 0x34U, 0x6dU, 0xc8U,
        0x92U, 0xc0U, 0x63U, 0xb1U, 0x9fU, 0x64U, 0x4dU, 0xf5U,
        0xf4U, 0xbaU, 0xa6U, 0x99U, 0xccU, 0x9dU, 0x0cU, 0x53U
    };

    uint8_t xof32[32];
    int16_t p_in[SELENE_N];
    int16_t p_hat[SELENE_N];
    int16_t p_rec[SELENE_N];
    uint16_t enc_blk[24];
    uint16_t tie_24way[24];
    selene1_sk_t sk1;
    uint8_t ct1[SELENE1_CIPHERTEXT_SIZE];
    uint8_t ss_enc[SELENE_SHARED_SECRET_SIZE];
    uint8_t ss_dec[SELENE_SHARED_SECRET_SIZE];
    uint8_t ss_rej[SELENE_SHARED_SECRET_SIZE];
    uint32_t fail = 0U;
    size_t i;

    /* 1. FIPS 202 SHAKE256("abc", 32) KAT */
    selene_shake256(xof32, sizeof(xof32), msg_abc, sizeof(msg_abc));
    fail |= (1U - selene_ct_eq(xof32, shake256_abc_exp, sizeof(shake256_abc_exp)));

    /* 2. 288-point NTT / InvNTT round-trip on active dispatch tier */
    for (i = 0U; i < SELENE_N; i++) {
        int32_t v = (int32_t)(i * 37U + 19U);
        int32_t q_est = (int32_t)(((uint64_t)(uint32_t)v * SELENE_BARRETT_MULT26) >> SELENE_BARRETT_SHIFT26);
        int32_t r = v - q_est * SELENE_Q - SELENE_Q;
        p_in[i] = (int16_t)(r + (int32_t)((uint32_t)SELENE_Q & selene_sra31_u32(r)));
    }
    selene_dispatch_ntt288(p_hat, p_in);
    selene_dispatch_intt288(p_rec, p_hat);
    for (i = 0U; i < SELENE_N; i++) {
        fail |= ((uint32_t)(uint16_t)p_in[i] ^ (uint32_t)(uint16_t)p_rec[i]);
    }

    /* 3. Leech block encode/decode round-trip + Voronoi 24-way tie KAT */
    selene_leech_encode_block(enc_blk, 0x5A3C9FU);
    fail |= (selene_leech_decode_block(enc_blk) ^ 0x5A3C9FU);
    for (i = 0U; i < 12U; i++) {
        tie_24way[2U * i] = 864U;
        tie_24way[2U * i + 1U] = 0U;
    }
    fail |= (selene_leech_decode_block(tie_24way) ^ 0x8852DBU);

    /* 4. SELENE-1 canonical KAT #0 (honest round-trip + tampered u[0] implicit rejection) */
    if (selene1_sk_expand(&sk1, kat1_dk_seed) != 0) {
        fail |= 1U;
    }
    if (selene1_encaps_pk_derand(ct1, ss_enc, &sk1.pub, kat1_coins) != 0) {
        fail |= 1U;
    }
    fail |= (1U - selene_ct_eq(ss_enc, kat1_ss_exp, 32U));
    if (selene1_decaps(ss_dec, ct1, &sk1) != 0) {
        fail |= 1U;
    }
    fail |= (1U - selene_ct_eq(ss_dec, kat1_ss_exp, 32U));

    ct1[0] ^= 0x01U;
    if (selene1_decaps(ss_rej, ct1, &sk1) != 0) {
        fail |= 1U;
    }
    fail |= (1U - selene_ct_eq(ss_rej, kat1_rej_u0_exp, 32U));

    selene_secure_wipe(xof32, sizeof(xof32));
    selene_secure_wipe(p_in, sizeof(p_in));
    selene_secure_wipe(p_hat, sizeof(p_hat));
    selene_secure_wipe(p_rec, sizeof(p_rec));
    selene_secure_wipe(enc_blk, sizeof(enc_blk));
    selene_secure_wipe(tie_24way, sizeof(tie_24way));
    selene_secure_wipe(&sk1, sizeof(sk1));
    selene_secure_wipe(ct1, sizeof(ct1));
    selene_secure_wipe(ss_enc, sizeof(ss_enc));
    selene_secure_wipe(ss_dec, sizeof(ss_dec));
    selene_secure_wipe(ss_rej, sizeof(ss_rej));

    return fail;
}

int selene_selftest(void) {
    uint32_t fail = selftest_selene_primitives();
    selene_wipe_c_stack();
    selene_clobber_scratch_regs();
    return (fail == 0U) ? 0 : -1;
}
