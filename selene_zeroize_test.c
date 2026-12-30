/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 *
 * Zeroization, 48 KiB stack-frame, full SIMD (XMM/YMM/ZMM/NEON) + scratch GPR
 * register-hygiene, Leech block codec, and non-vacuous selftest KAT #0
 * verification suite for selene-c.
 */

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "selene.h"
#include "selene_internal.h"

#define SELENE_RESIDUE_PAD_WORDS 256U
#define SELENE_RESIDUE_WINDOW    (48UL * 1024UL)
#define SELENE_STACK_WORDS       (SELENE_RESIDUE_WINDOW / 8UL)
#define SELENE_SIMD_WORDS        288U
#define SELENE_TOTAL_WORDS       (SELENE_STACK_WORDS + SELENE_SIMD_WORDS)
#define SELENE_RESIDUE_SENTINEL  0x5A5A5A5A5A5A5A5AULL
#define SELENE_MAX_TARGETS       2048U

#if defined(__SANITIZE_ADDRESS__) || __has_feature(address_sanitizer) || __has_feature(memory_sanitizer)
#define SELENE_SANITIZER_NO_STACK_PROBE 1
#else
#define SELENE_SANITIZER_NO_STACK_PROBE 0
#endif

static int g_zeroize_failures = 0;
static volatile uint64_t g_selene_sink = 0ULL;

typedef void (*selene_probe_cb_t)(const void *ctx);

#if defined(__clang__)
#define SELENE_NOSAN __attribute__((no_sanitize("address", "memory", "undefined")))
#elif defined(__GNUC__)
#define SELENE_NOSAN __attribute__((no_sanitize_address, no_sanitize_undefined))
#else
#define SELENE_NOSAN
#endif

/* =========================================================================
 * Full SIMD (XMM / YMM0..15 / ZMM0..31 / NEON) + Scratch GPR Capture
 * ========================================================================= */

#if (defined(__GNUC__) || defined(__clang__)) && \
    (defined(__x86_64__) || defined(_M_X64) || defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#define SELENE_HAS_REG_TEST_HELPERS 1

typedef struct {
    selene_probe_cb_t fn;              /* offset 0 */
    const void *ctx;                   /* offset 8 */
    uint64_t saved_rsp;                /* offset 16 */
    uint32_t simd_mode;                /* offset 24: 0=XMM, 1=YMM0..15, 2=ZMM0..31 */
    uint32_t pad32;                    /* offset 28 */
    uint64_t pad64[4];                 /* offset 32..63 */
    uint64_t regs[SELENE_SIMD_WORDS];  /* offset 64: [0..31]=GPRs, [32..287]=SIMD (offset 320) */
} selene_reg_probe_t;

typedef char check_probe_fn_off[(offsetof(selene_reg_probe_t, fn) == 0U) ? 1 : -1];
typedef char check_probe_ctx_off[(offsetof(selene_reg_probe_t, ctx) == 8U) ? 1 : -1];
typedef char check_probe_rsp_off[(offsetof(selene_reg_probe_t, saved_rsp) == 16U) ? 1 : -1];
typedef char check_probe_mode_off[(offsetof(selene_reg_probe_t, simd_mode) == 24U) ? 1 : -1];
typedef char check_probe_regs_off[(offsetof(selene_reg_probe_t, regs) == 64U) ? 1 : -1];

static SELENE_ALIGN64 selene_reg_probe_t g_reg_probe;

#if !defined(SELENE_FORCE_PORTABLE) && !defined(SELENE_PUREC_ONLY) && \
    (defined(__ARM_NEON) || defined(_M_ARM64))
#define SELENE_ARM64_HAS_NEON_ASM 1
#else
#define SELENE_ARM64_HAS_NEON_ASM 0
#endif

static uint32_t selene_active_simd_dump_mode(void) {
#if defined(__x86_64__) || defined(_M_X64)
    selene_tier_t tier = selene_tier_code();
    if (tier == SELENE_TIER_AVX512 && selene_tier_supported(SELENE_TIER_AVX512)) {
        return 2U;
    }
    if (tier == SELENE_TIER_AVX2 && selene_tier_supported(SELENE_TIER_AVX2)) {
        return 1U;
    }
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#if SELENE_ARM64_HAS_NEON_ASM
    if (selene_tier_supported(SELENE_TIER_ARM64)) {
        return 1U;
    }
#endif
#endif
    return 0U;
}

#if defined(__x86_64__) || defined(_M_X64)
#if !defined(_WIN32) && !defined(__CYGWIN__)
#define SELENE_X86_DUMP_BODY \
    "movq %%rax,  64(%%rbx)\n\t" \
    "movq %%rcx,  72(%%rbx)\n\t" \
    "movq %%rdx,  80(%%rbx)\n\t" \
    "movq %%rsi,  88(%%rbx)\n\t" \
    "movq %%rdi,  96(%%rbx)\n\t" \
    "movq %%r8,  104(%%rbx)\n\t" \
    "movq %%r9,  112(%%rbx)\n\t" \
    "movq %%r10, 120(%%rbx)\n\t" \
    "movq %%r11, 128(%%rbx)\n\t" \
    "cmpl $2, 24(%%rbx)\n\t" \
    "je 2f\n\t" \
    "cmpl $1, 24(%%rbx)\n\t" \
    "je 1f\n\t" \
    "movdqu %%xmm0,  320(%%rbx)\n\t" \
    "movdqu %%xmm1,  336(%%rbx)\n\t" \
    "movdqu %%xmm2,  352(%%rbx)\n\t" \
    "movdqu %%xmm3,  368(%%rbx)\n\t" \
    "movdqu %%xmm4,  384(%%rbx)\n\t" \
    "movdqu %%xmm5,  400(%%rbx)\n\t" \
    "movdqu %%xmm6,  416(%%rbx)\n\t" \
    "movdqu %%xmm7,  432(%%rbx)\n\t" \
    "movdqu %%xmm8,  448(%%rbx)\n\t" \
    "movdqu %%xmm9,  464(%%rbx)\n\t" \
    "movdqu %%xmm10, 480(%%rbx)\n\t" \
    "movdqu %%xmm11, 496(%%rbx)\n\t" \
    "movdqu %%xmm12, 512(%%rbx)\n\t" \
    "movdqu %%xmm13, 528(%%rbx)\n\t" \
    "movdqu %%xmm14, 544(%%rbx)\n\t" \
    "movdqu %%xmm15, 560(%%rbx)\n\t" \
    "jmp 3f\n\t" \
    "1:\n\t" \
    "vmovdqu %%ymm0,  320(%%rbx)\n\t" \
    "vmovdqu %%ymm1,  352(%%rbx)\n\t" \
    "vmovdqu %%ymm2,  384(%%rbx)\n\t" \
    "vmovdqu %%ymm3,  416(%%rbx)\n\t" \
    "vmovdqu %%ymm4,  448(%%rbx)\n\t" \
    "vmovdqu %%ymm5,  480(%%rbx)\n\t" \
    "vmovdqu %%ymm6,  512(%%rbx)\n\t" \
    "vmovdqu %%ymm7,  544(%%rbx)\n\t" \
    "vmovdqu %%ymm8,  576(%%rbx)\n\t" \
    "vmovdqu %%ymm9,  608(%%rbx)\n\t" \
    "vmovdqu %%ymm10, 640(%%rbx)\n\t" \
    "vmovdqu %%ymm11, 672(%%rbx)\n\t" \
    "vmovdqu %%ymm12, 704(%%rbx)\n\t" \
    "vmovdqu %%ymm13, 736(%%rbx)\n\t" \
    "vmovdqu %%ymm14, 768(%%rbx)\n\t" \
    "vmovdqu %%ymm15, 800(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "jmp 3f\n\t" \
    "2:\n\t" \
    "vmovdqu64 %%zmm0,   320(%%rbx)\n\t" \
    "vmovdqu64 %%zmm1,   384(%%rbx)\n\t" \
    "vmovdqu64 %%zmm2,   448(%%rbx)\n\t" \
    "vmovdqu64 %%zmm3,   512(%%rbx)\n\t" \
    "vmovdqu64 %%zmm4,   576(%%rbx)\n\t" \
    "vmovdqu64 %%zmm5,   640(%%rbx)\n\t" \
    "vmovdqu64 %%zmm6,   704(%%rbx)\n\t" \
    "vmovdqu64 %%zmm7,   768(%%rbx)\n\t" \
    "vmovdqu64 %%zmm8,   832(%%rbx)\n\t" \
    "vmovdqu64 %%zmm9,   896(%%rbx)\n\t" \
    "vmovdqu64 %%zmm10,  960(%%rbx)\n\t" \
    "vmovdqu64 %%zmm11, 1024(%%rbx)\n\t" \
    "vmovdqu64 %%zmm12, 1088(%%rbx)\n\t" \
    "vmovdqu64 %%zmm13, 1152(%%rbx)\n\t" \
    "vmovdqu64 %%zmm14, 1216(%%rbx)\n\t" \
    "vmovdqu64 %%zmm15, 1280(%%rbx)\n\t" \
    "vmovdqu64 %%zmm16, 1344(%%rbx)\n\t" \
    "vmovdqu64 %%zmm17, 1408(%%rbx)\n\t" \
    "vmovdqu64 %%zmm18, 1472(%%rbx)\n\t" \
    "vmovdqu64 %%zmm19, 1536(%%rbx)\n\t" \
    "vmovdqu64 %%zmm20, 1600(%%rbx)\n\t" \
    "vmovdqu64 %%zmm21, 1664(%%rbx)\n\t" \
    "vmovdqu64 %%zmm22, 1728(%%rbx)\n\t" \
    "vmovdqu64 %%zmm23, 1792(%%rbx)\n\t" \
    "vmovdqu64 %%zmm24, 1856(%%rbx)\n\t" \
    "vmovdqu64 %%zmm25, 1920(%%rbx)\n\t" \
    "vmovdqu64 %%zmm26, 1984(%%rbx)\n\t" \
    "vmovdqu64 %%zmm27, 2048(%%rbx)\n\t" \
    "vmovdqu64 %%zmm28, 2112(%%rbx)\n\t" \
    "vmovdqu64 %%zmm29, 2176(%%rbx)\n\t" \
    "vmovdqu64 %%zmm30, 2240(%%rbx)\n\t" \
    "vmovdqu64 %%zmm31, 2304(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "3:"
#else
/* Windows x64 ABI: XMM6..XMM15 low 128b and RSI/RDI are callee-saved; upper YMM/ZMM lanes and ZMM16..31 are volatile. */
#define SELENE_X86_DUMP_BODY \
    "movq %%rax,  64(%%rbx)\n\t" \
    "movq %%rcx,  72(%%rbx)\n\t" \
    "movq %%rdx,  80(%%rbx)\n\t" \
    "movq %%r8,   88(%%rbx)\n\t" \
    "movq %%r9,   96(%%rbx)\n\t" \
    "movq %%r10, 104(%%rbx)\n\t" \
    "movq %%r11, 112(%%rbx)\n\t" \
    "cmpl $2, 24(%%rbx)\n\t" \
    "je 2f\n\t" \
    "cmpl $1, 24(%%rbx)\n\t" \
    "je 1f\n\t" \
    "movdqu %%xmm0, 320(%%rbx)\n\t" \
    "movdqu %%xmm1, 336(%%rbx)\n\t" \
    "movdqu %%xmm2, 352(%%rbx)\n\t" \
    "movdqu %%xmm3, 368(%%rbx)\n\t" \
    "movdqu %%xmm4, 384(%%rbx)\n\t" \
    "movdqu %%xmm5, 400(%%rbx)\n\t" \
    "jmp 3f\n\t" \
    "1:\n\t" \
    "vmovdqu %%ymm0, 320(%%rbx)\n\t" \
    "vmovdqu %%ymm1, 352(%%rbx)\n\t" \
    "vmovdqu %%ymm2, 384(%%rbx)\n\t" \
    "vmovdqu %%ymm3, 416(%%rbx)\n\t" \
    "vmovdqu %%ymm4, 448(%%rbx)\n\t" \
    "vmovdqu %%ymm5, 480(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm6,  512(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm7,  528(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm8,  544(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm9,  560(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm10, 576(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm11, 592(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm12, 608(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm13, 624(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm14, 640(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm15, 656(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "jmp 3f\n\t" \
    "2:\n\t" \
    "vmovdqu64 %%zmm0,   320(%%rbx)\n\t" \
    "vmovdqu64 %%zmm1,   384(%%rbx)\n\t" \
    "vmovdqu64 %%zmm2,   448(%%rbx)\n\t" \
    "vmovdqu64 %%zmm3,   512(%%rbx)\n\t" \
    "vmovdqu64 %%zmm4,   576(%%rbx)\n\t" \
    "vmovdqu64 %%zmm5,   640(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm6,   704(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm6,   720(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm7,   752(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm7,   768(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm8,   800(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm8,   816(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm9,   848(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm9,   864(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm10,  896(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm10,  912(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm11,  944(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm11,  960(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm12,  992(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm12, 1008(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm13, 1040(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm13, 1056(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm14, 1088(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm14, 1104(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm15, 1136(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm15, 1152(%%rbx)\n\t" \
    "vmovdqu64 %%zmm16, 1344(%%rbx)\n\t" \
    "vmovdqu64 %%zmm17, 1408(%%rbx)\n\t" \
    "vmovdqu64 %%zmm18, 1472(%%rbx)\n\t" \
    "vmovdqu64 %%zmm19, 1536(%%rbx)\n\t" \
    "vmovdqu64 %%zmm20, 1600(%%rbx)\n\t" \
    "vmovdqu64 %%zmm21, 1664(%%rbx)\n\t" \
    "vmovdqu64 %%zmm22, 1728(%%rbx)\n\t" \
    "vmovdqu64 %%zmm23, 1792(%%rbx)\n\t" \
    "vmovdqu64 %%zmm24, 1856(%%rbx)\n\t" \
    "vmovdqu64 %%zmm25, 1920(%%rbx)\n\t" \
    "vmovdqu64 %%zmm26, 1984(%%rbx)\n\t" \
    "vmovdqu64 %%zmm27, 2048(%%rbx)\n\t" \
    "vmovdqu64 %%zmm28, 2112(%%rbx)\n\t" \
    "vmovdqu64 %%zmm29, 2176(%%rbx)\n\t" \
    "vmovdqu64 %%zmm30, 2240(%%rbx)\n\t" \
    "vmovdqu64 %%zmm31, 2304(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "3:"
#endif
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
#define SELENE_ARM64_DUMP_X18 "str x18,      [x19, #272]\n\t"
#else
#define SELENE_ARM64_DUMP_X18 ""
#endif
#if SELENE_ARM64_HAS_NEON_ASM
#define SELENE_ARM64_DUMP_NEON \
    "ldr w0, [x19, #24]\n\t" \
    "cbz w0, 1f\n\t" \
    "mov x0, v8.d[1]\n\t" \
    "mov x1, v9.d[1]\n\t" \
    "stp x0, x1,   [x19, #208]\n\t" \
    "mov x0, v10.d[1]\n\t" \
    "mov x1, v11.d[1]\n\t" \
    "stp x0, x1,   [x19, #224]\n\t" \
    "mov x0, v12.d[1]\n\t" \
    "mov x1, v13.d[1]\n\t" \
    "stp x0, x1,   [x19, #240]\n\t" \
    "mov x0, v14.d[1]\n\t" \
    "mov x1, v15.d[1]\n\t" \
    "stp x0, x1,   [x19, #256]\n\t" \
    "stp q0,  q1,  [x19, #320]\n\t" \
    "stp q2,  q3,  [x19, #352]\n\t" \
    "stp q4,  q5,  [x19, #384]\n\t" \
    "stp q6,  q7,  [x19, #416]\n\t" \
    "stp q16, q17, [x19, #448]\n\t" \
    "stp q18, q19, [x19, #480]\n\t" \
    "stp q20, q21, [x19, #512]\n\t" \
    "stp q22, q23, [x19, #544]\n\t" \
    "stp q24, q25, [x19, #576]\n\t" \
    "stp q26, q27, [x19, #608]\n\t" \
    "stp q28, q29, [x19, #640]\n\t" \
    "stp q30, q31, [x19, #672]\n\t" \
    "1:"
#else
#define SELENE_ARM64_DUMP_NEON "nop"
#endif
#define SELENE_ARM64_DUMP_BODY \
    "stp x0,  x1,  [x19, #64]\n\t" \
    "stp x2,  x3,  [x19, #80]\n\t" \
    "stp x4,  x5,  [x19, #96]\n\t" \
    "stp x6,  x7,  [x19, #112]\n\t" \
    "stp x8,  x9,  [x19, #128]\n\t" \
    "stp x10, x11, [x19, #144]\n\t" \
    "stp x12, x13, [x19, #160]\n\t" \
    "stp x14, x15, [x19, #176]\n\t" \
    "stp x16, x17, [x19, #192]\n\t" \
    SELENE_ARM64_DUMP_X18 \
    SELENE_ARM64_DUMP_NEON
#endif

static SELENE_NOINLINE SELENE_NOSAN void selene_call_and_dump_regs(
    selene_probe_cb_t fn, const void *ctx, uint64_t regs[SELENE_SIMD_WORDS]) {
    memset(&g_reg_probe, 0, sizeof(g_reg_probe));
    g_reg_probe.fn = fn;
    g_reg_probe.ctx = ctx;
    g_reg_probe.saved_rsp = 0ULL;
    g_reg_probe.simd_mode = selene_active_simd_dump_mode();
    g_reg_probe.pad32 = 0U;
    g_reg_probe.pad64[0] = 0ULL;

    selene_clobber_scratch_regs();

#if SELENE_SANITIZER_NO_STACK_PROBE
    fn(ctx);
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        SELENE_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "cc", "memory");
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__(
        "mov x19, %0\n\t"
        SELENE_ARM64_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "x19", "x0", "x1", "cc", "memory");
#endif
#else
#if defined(__x86_64__) || defined(_M_X64)
#if !defined(_WIN32) && !defined(__CYGWIN__)
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        "movq %%rsp, 16(%%rbx)\n\t"
        "andq $-16, %%rsp\n\t"
        "movq 8(%%rbx), %%rdi\n\t"
        "call *0(%%rbx)\n\t"
        "movq 16(%%rbx), %%rsp\n\t"
        SELENE_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "rax", "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7",
          "xmm8", "xmm9", "xmm10", "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
          "cc", "memory");
#else
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        "movq %%rsp, 16(%%rbx)\n\t"
        "andq $-16, %%rsp\n\t"
        "subq $32, %%rsp\n\t"
        "movq 8(%%rbx), %%rcx\n\t"
        "call *0(%%rbx)\n\t"
        "movq 16(%%rbx), %%rsp\n\t"
        SELENE_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
          "cc", "memory");
#endif
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__(
        "mov x19, %0\n\t"
        "ldr x0, [x19, #8]\n\t"
        "ldr x1, [x19, #0]\n\t"
        "blr x1\n\t"
        SELENE_ARM64_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "x19", "x30", "x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7",
          "x8", "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17",
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
          "x18",
#endif
#if SELENE_ARM64_HAS_NEON_ASM
          "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
          "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23",
          "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
#endif
          "cc", "memory");
#endif
#endif

    {
        size_t i;
        volatile uint8_t *vp = (volatile uint8_t *)&g_reg_probe;
        for (i = 0U; i < SELENE_SIMD_WORDS; i++) {
            regs[i] = g_reg_probe.regs[i];
        }
        SELENE_MSAN_UNPOISON(regs, SELENE_SIMD_WORDS * sizeof(uint64_t));
        for (i = 0U; i < sizeof(g_reg_probe); i++) {
            vp[i] = 0U;
        }
    }
    selene_compiler_barrier();
}

#if defined(__x86_64__) || defined(_M_X64) || SELENE_ARM64_HAS_NEON_ASM
static SELENE_NOINLINE SELENE_NOSAN void selene_dirty_simd_reg_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__("movq %0, %%xmm3\n\txorq %0, %0" : "+r"(unmasked) : : "cc", "memory");
#elif SELENE_ARM64_HAS_NEON_ASM
    __asm__ __volatile__("fmov d3, %0\n\tmov %0, xzr" : "+r"(unmasked) : : "memory");
#endif
}
#endif

#if !SELENE_SANITIZER_NO_STACK_PROBE
static SELENE_NOINLINE SELENE_NOSAN void selene_dirty_gpr_reg_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__("movq %0, %%r10\n\txorq %0, %0" : "+r"(unmasked) : : "r10", "cc", "memory");
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__("mov x9, %0\n\tmov %0, xzr" : "+r"(unmasked) : : "x9", "memory");
#endif
}
#endif

#if defined(__x86_64__) || defined(_M_X64)
static SELENE_NOINLINE SELENE_NOSAN void selene_dirty_ymm_upper_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "vmovq %0, %%xmm0\n\t"
        "xorq %0, %0\n\t"
        "vpxor %%ymm11, %%ymm11, %%ymm11\n\t"
        "vinserti128 $1, %%xmm0, %%ymm11, %%ymm11\n\t"
        "vpxor %%ymm0, %%ymm0, %%ymm0"
        : "+r"(unmasked)
        :
        : "xmm0", "cc", "memory");
}

static SELENE_NOINLINE SELENE_NOSAN void selene_dirty_zmm_upper_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "vpbroadcastq %0, %%zmm27\n\t"
        "xorq %0, %0"
        : "+r"(unmasked)
        :
        : "cc", "memory");
}
#elif SELENE_ARM64_HAS_NEON_ASM
static SELENE_NOINLINE SELENE_NOSAN void selene_dirty_neon_v11_hi_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "ins v11.d[1], %0\n\t"
        "mov %0, xzr"
        : "+r"(unmasked)
        :
        : "memory");
}
#endif

#else
#define SELENE_HAS_REG_TEST_HELPERS 0
static SELENE_NOINLINE SELENE_NOSAN void selene_call_and_dump_regs(
    selene_probe_cb_t fn, const void *ctx, uint64_t regs[SELENE_SIMD_WORDS]) {
    memset(regs, 0, SELENE_SIMD_WORDS * sizeof(uint64_t));
    selene_clobber_scratch_regs();
    fn(ctx);
}
#endif

/* =========================================================================
 * 48 KiB Stack Sentinel Window & Register Residue Harness
 * ========================================================================= */

#if !SELENE_SANITIZER_NO_STACK_PROBE
static SELENE_NOINLINE uintptr_t seed_or_read_stack_window(
    int read_mode, uint64_t out[SELENE_STACK_WORDS]) {
    volatile uint64_t window[SELENE_STACK_WORDS];
    volatile uintptr_t addr = (uintptr_t)&window[0];
    size_t i;
    if (read_mode == 0) {
        for (i = 0U; i < SELENE_STACK_WORDS; i++) {
            window[i] = SELENE_RESIDUE_SENTINEL;
        }
    } else {
#if (defined(__GNUC__) || defined(__clang__)) && defined(__x86_64__)
        {
            volatile unsigned long vg_args[6];
            unsigned long vg_res = 0UL;
            vg_args[0] = 0x4d430002UL;
            vg_args[1] = (unsigned long)addr;
            vg_args[2] = (unsigned long)sizeof(window);
            vg_args[3] = 0UL;
            vg_args[4] = 0UL;
            vg_args[5] = 0UL;
            __asm__ __volatile__(
                "rolq $3,  %%rdi ; rolq $13, %%rdi\n\t"
                "rolq $61, %%rdi ; rolq $51, %%rdi\n\t"
                "xchgq %%rbx, %%rbx"
                : "=d"(vg_res)
                : "a"(&vg_args[0]), "0"(0UL)
                : "cc", "memory");
            (void)vg_res;
        }
#elif (defined(__GNUC__) || defined(__clang__)) && defined(__aarch64__)
        {
            volatile uint64_t vg_args[6];
            uint64_t vg_res = 0ULL;
            vg_args[0] = 0x4d430002ULL;
            vg_args[1] = (uint64_t)addr;
            vg_args[2] = (uint64_t)sizeof(window);
            vg_args[3] = 0ULL;
            vg_args[4] = 0ULL;
            vg_args[5] = 0ULL;
            __asm__ __volatile__(
                "mov x3, %1\n\t"
                "mov x4, %2\n\t"
                "ror x12, x12, #3  ; ror x12, x12, #13\n\t"
                "ror x12, x12, #51 ; ror x12, x12, #61\n\t"
                "orr x10, x10, x10\n\t"
                "mov %0, x3"
                : "=r"(vg_res)
                : "r"((uint64_t)0ULL), "r"(&vg_args[0])
                : "cc", "memory", "x3", "x4");
            (void)vg_res;
        }
#endif
        for (i = 0U; i < SELENE_STACK_WORDS; i++) {
            out[i] = window[i];
        }
    }
    selene_compiler_barrier();
    return addr;
}
#endif

static SELENE_NOINLINE SELENE_NOSAN uint64_t selene_residue_deep(
    selene_probe_cb_t fn, const void *ctx, size_t idx,
    uint64_t regs[SELENE_SIMD_WORDS]) {
    volatile uint64_t pad[SELENE_RESIDUE_PAD_WORDS];
    volatile size_t vidx = idx;
    pad[vidx % SELENE_RESIDUE_PAD_WORDS] = 1ULL;
    pad[(vidx + 7U) % SELENE_RESIDUE_PAD_WORDS] = 2ULL;
    pad[(vidx + 63U) % SELENE_RESIDUE_PAD_WORDS] = 3ULL;
    pad[(vidx + 255U) % SELENE_RESIDUE_PAD_WORDS] = 4ULL;
    selene_call_and_dump_regs(fn, ctx, regs);
    return pad[(vidx + 7U) % SELENE_RESIDUE_PAD_WORDS] ^
           pad[(vidx + 255U) % SELENE_RESIDUE_PAD_WORDS];
}

static SELENE_NOINLINE size_t capture_selene_frame_and_reg_residue(
    selene_probe_cb_t fn, const void *ctx, uint64_t dst[SELENE_TOTAL_WORDS]) {
    static uint64_t simd[SELENE_SIMD_WORDS];
#if !SELENE_SANITIZER_NO_STACK_PROBE
    uintptr_t a0, a1;
    size_t i, written = 0U;
#endif

    memset(simd, 0, sizeof(simd));
#if (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
    __asm__ __volatile__(
        "xorl %%ebx, %%ebx\n\t"
        "xorl %%esi, %%esi\n\t"
        "xorl %%edi, %%edi\n\t"
        "xorl %%r12d, %%r12d\n\t"
        "xorl %%r13d, %%r13d\n\t"
        "xorl %%r14d, %%r14d\n\t"
        "xorl %%r15d, %%r15d"
        :
        :
        : "rbx", "rsi", "rdi", "r12", "r13", "r14", "r15", "cc");
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__aarch64__) || defined(__arm64__))
    __asm__ __volatile__(
        "mov x19, xzr\n\t"
        "mov x20, xzr\n\t"
        "mov x21, xzr\n\t"
        "mov x22, xzr\n\t"
        "mov x23, xzr\n\t"
        "mov x24, xzr\n\t"
        "mov x25, xzr\n\t"
        "mov x26, xzr\n\t"
        "mov x27, xzr\n\t"
        "mov x28, xzr"
        :
        :
        : "x19", "x20", "x21", "x22", "x23", "x24", "x25", "x26", "x27", "x28");
#endif
#if !SELENE_SANITIZER_NO_STACK_PROBE
    a0 = seed_or_read_stack_window(0, dst);
#endif
    selene_clobber_scratch_regs();
    g_selene_sink = selene_residue_deep(fn, ctx, 0U, simd);
#if !SELENE_SANITIZER_NO_STACK_PROBE
    a1 = seed_or_read_stack_window(1, dst);

    if (a0 != a1) {
        (void)fprintf(stderr, "FAIL: stack window address mismatch (0x%llx != 0x%llx)\n",
                      (unsigned long long)a0, (unsigned long long)a1);
        g_zeroize_failures++;
    }

    memcpy(&dst[SELENE_STACK_WORDS], simd, sizeof(simd));
    selene_secure_wipe(simd, sizeof(simd));

    for (i = 0U; i < SELENE_STACK_WORDS; i++) {
        if (dst[i] != SELENE_RESIDUE_SENTINEL) {
            written++;
        }
    }
    return written;
#else
    memset(dst, 0, SELENE_STACK_WORDS * sizeof(uint64_t));
    memcpy(&dst[SELENE_STACK_WORDS], simd, sizeof(simd));
    selene_secure_wipe(simd, sizeof(simd));
    return 1U;
#endif
}

/* =========================================================================
 * Target Word Extraction & Window Scanners
 * ========================================================================= */

typedef struct {
    uint64_t words[SELENE_MAX_TARGETS];
    size_t count;
    uint32_t words32[SELENE_MAX_TARGETS];
    size_t count32;
} target_list_t;

static void targets_init(target_list_t *t) {
    t->count = 0U;
    t->count32 = 0U;
}

static bool selene_is_high_entropy_word(uint64_t w) {
    size_t b, nz_bytes = 0U, bits = 0U;
    uint64_t v = w;
    if (w == 0ULL || w == ~0ULL || w == SELENE_RESIDUE_SENTINEL) {
        return false;
    }
    for (b = 0U; b < 8U; b++) {
        uint8_t byte_val = (uint8_t)((w >> (8U * b)) & 0xFFU);
        if (byte_val != 0x00U && byte_val != 0xFFU) {
            nz_bytes++;
        }
    }
    while (v != 0ULL) {
        v &= (v - 1ULL);
        bits++;
    }
    return (nz_bytes >= 4U) && (bits >= 8U) && (bits <= 56U);
}

static void targets_add_word(target_list_t *t, uint64_t w) {
    size_t i;
    if (!selene_is_high_entropy_word(w)) {
        return;
    }
    for (i = 0U; i < t->count; i++) {
        if (t->words[i] == w) {
            return;
        }
    }
    if (t->count < SELENE_MAX_TARGETS) {
        t->words[t->count++] = w;
    }
}

static void targets_add_word32_exact(target_list_t *t, uint32_t u) {
    size_t i;
    if (u == 0U || u == 0xFFFFFFFFU || u == (uint32_t)SELENE_RESIDUE_SENTINEL || u < 1024U) {
        return;
    }
    if ((u & (u - 1U)) == 0U) {
        return;
    }
    for (i = 0U; i < t->count32; i++) {
        if (t->words32[i] == u) {
            return;
        }
    }
    if (t->count32 < SELENE_MAX_TARGETS) {
        t->words32[t->count32++] = u;
    }
}

static void targets_add_bytes(target_list_t *t, const uint8_t *buf, size_t len) {
    size_t i;
    for (i = 0U; i + 8U <= len; i += 8U) {
        uint64_t w_le = selene_load_le64(&buf[i]);
        uint64_t w_native = 0ULL;
        memcpy(&w_native, &buf[i], 8U);
        targets_add_word(t, w_le);
        targets_add_word(t, w_native);
    }
}

static bool scan_for_selene_words(
    const uint64_t window[SELENE_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = 0U; i < SELENE_TOTAL_WORDS; i++) {
        uint64_t w = window[i];
        uint32_t w_lo, w_hi;
        if (w == 0ULL || (i < SELENE_STACK_WORDS && w == SELENE_RESIDUE_SENTINEL)) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
        w_lo = (uint32_t)w;
        w_hi = (uint32_t)(w >> 32U);
        for (j = 0U; j < targets->count32; j++) {
            uint32_t t32 = targets->words32[j];
            if (t32 != 0U && (w_lo == t32 || w_hi == t32)) {
                *leaked_word = (uint64_t)t32;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}

#if !SELENE_SANITIZER_NO_STACK_PROBE
static bool scan_for_selene_words_in_stack(
    const uint64_t window[SELENE_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = 0U; i < SELENE_STACK_WORDS; i++) {
        uint64_t w = window[i];
        if (w == 0ULL || w == SELENE_RESIDUE_SENTINEL) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}
#endif

#if SELENE_HAS_REG_TEST_HELPERS
static bool scan_for_selene_words_in_regs(
    const uint64_t window[SELENE_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = SELENE_STACK_WORDS; i < SELENE_TOTAL_WORDS; i++) {
        uint64_t w = window[i];
        if (w == 0ULL) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}
#endif

static void assert_no_leak(
    const char *tier_name, const char *op_name, size_t written,
    const uint64_t res[SELENE_TOTAL_WORDS], const target_list_t *targets) {
    uint64_t word = 0ULL;
    size_t off = 0U;
#if !SELENE_SANITIZER_NO_STACK_PROBE
    if (written == 0U) {
        (void)fprintf(stderr, "FAIL [%s] %s: probe missed stack window\n", tier_name, op_name);
        g_zeroize_failures++;
        return;
    }
#else
    (void)written;
#endif
    if (scan_for_selene_words(res, targets, &word, &off)) {
        const char *where = (off < SELENE_RESIDUE_WINDOW) ? "stack" : "SIMD/GPR register";
        (void)fprintf(stderr, "FAIL [%s] %s leaked word 0x%016llx in %s at offset %u\n",
                      tier_name, op_name, (unsigned long long)word, where, (unsigned)off);
        g_zeroize_failures++;
    }
}

/* =========================================================================
 * 1. Direct selene_zeroize() & selene*_sk_zeroize() Verification
 * ========================================================================= */

static void test_zeroize_primitive(void) {
    static selene1_sk_t sk1;
    static selene3_sk_t sk3;
    static selene5_sk_t sk5;
    uint8_t buf[1056];
    static const size_t sizes[] = {0U, 1U, 7U, 15U, 16U, 31U, 32U, 63U, 64U, 128U, 256U, 512U, 1024U};
    size_t s_idx, i;

    selene_zeroize(NULL, 0U);
    selene_zeroize(NULL, 64U);
    selene1_sk_zeroize(NULL);
    selene3_sk_zeroize(NULL);
    selene5_sk_zeroize(NULL);

    memset(&sk1, 0xA5, sizeof(sk1));
    selene1_sk_zeroize(&sk1);
    for (i = 0U; i < sizeof(sk1); i++) {
        if (((const uint8_t *)&sk1)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: selene1_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    memset(&sk3, 0x5A, sizeof(sk3));
    selene3_sk_zeroize(&sk3);
    for (i = 0U; i < sizeof(sk3); i++) {
        if (((const uint8_t *)&sk3)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: selene3_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    memset(&sk5, 0x3C, sizeof(sk5));
    selene5_sk_zeroize(&sk5);
    for (i = 0U; i < sizeof(sk5); i++) {
        if (((const uint8_t *)&sk5)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: selene5_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    for (s_idx = 0U; s_idx < sizeof(sizes) / sizeof(sizes[0]); s_idx++) {
        size_t n = sizes[s_idx];
        size_t off;
        for (off = 0U; off < 16U; off++) {
            memset(buf, 0xCCU, sizeof(buf));
            selene_zeroize(buf + off, n);
            for (i = 0U; i < off; i++) {
                if (buf[i] != 0xCCU) {
                    (void)fprintf(stderr, "FAIL: selene_zeroize clobbered prefix\n");
                    g_zeroize_failures++;
                    return;
                }
            }
            for (i = 0U; i < n; i++) {
                if (buf[off + i] != 0x00U) {
                    (void)fprintf(stderr, "FAIL: selene_zeroize left non-zero byte\n");
                    g_zeroize_failures++;
                    return;
                }
            }
            for (i = off + n; i < sizeof(buf); i++) {
                if (buf[i] != 0xCCU) {
                    (void)fprintf(stderr, "FAIL: selene_zeroize clobbered suffix\n");
                    g_zeroize_failures++;
                    return;
                }
            }
        }
    }
    printf("selene_zeroize & selene*_sk_zeroize ... OK\n");
}

/* =========================================================================
 * 2. Mandatory Negative Controls (Stack, XMM/NEON, Upper YMM/ZMM, Scratch GPR)
 * ========================================================================= */

#if !SELENE_SANITIZER_NO_STACK_PROBE
typedef struct {
    uint64_t secret;
    size_t idx;
} neg_stack_ctx_t;

static SELENE_NOINLINE void leaky_selene_frame(uint64_t secret, size_t idx) {
    volatile uint64_t frame[64];
    size_t j;
    for (j = 0U; j < 64U; j++) {
        frame[j] = secret;
    }
    g_selene_sink = frame[(idx + 1U) % 64U];
}

static void cb_neg_stack(const void *p) {
    const neg_stack_ctx_t *c = (const neg_stack_ctx_t *)p;
    leaky_selene_frame(c->secret, c->idx);
}
#endif

#if SELENE_HAS_REG_TEST_HELPERS
#if defined(__x86_64__) || defined(_M_X64) || SELENE_ARM64_HAS_NEON_ASM
static SELENE_NOSAN void cb_neg_regs(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    selene_dirty_simd_reg_for_test(*masked);
}
#endif

#if !SELENE_SANITIZER_NO_STACK_PROBE
static SELENE_NOSAN void cb_neg_gpr(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    selene_dirty_gpr_reg_for_test(*masked);
}
#endif

#if defined(__x86_64__) || defined(_M_X64)
static SELENE_NOSAN void cb_neg_ymm_upper(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    selene_dirty_ymm_upper_for_test(*masked);
}

static SELENE_NOSAN void cb_neg_zmm_upper(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    selene_dirty_zmm_upper_for_test(*masked);
}
#elif SELENE_ARM64_HAS_NEON_ASM
static SELENE_NOSAN void cb_neg_neon_hi(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    selene_dirty_neon_v11_hi_for_test(*masked);
}
#endif
#endif

static void test_negative_controls(uint64_t res[SELENE_TOTAL_WORDS]) {
    static target_list_t targets;
    targets_init(&targets);
    res[0] = 0ULL;

#if !SELENE_SANITIZER_NO_STACK_PROBE
    {
        const uint64_t stack_canary = 0xCAFEBABE13579BDFULL;
        neg_stack_ctx_t sctx;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        sctx.secret = stack_canary;
        sctx.idx = 3U;
        written = capture_selene_frame_and_reg_residue(cb_neg_stack, &sctx, res);
        targets_init(&targets);
        targets_add_word(&targets, stack_canary);
        if (written == 0U || !scan_for_selene_words_in_stack(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_Stack did not detect intentional stack canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_Stack ... OK (caught 0x%016llx at stack offset %u)\n",
                   (unsigned long long)leaked, (unsigned)off);
        }
    }
#else
    printf("NegativeControl_Stack ... SKIPPED (sanitizer fake-stack/shadow active)\n");
#endif

#if SELENE_HAS_REG_TEST_HELPERS
#if defined(__x86_64__) || defined(_M_X64) || SELENE_ARM64_HAS_NEON_ASM
#if SELENE_ARM64_HAS_NEON_ASM
    if (selene_tier_supported(SELENE_TIER_ARM64))
#endif
    {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t reg_secret = 0xFEEDFACECAFEBEEFULL;
        uint64_t masked = reg_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        written = capture_selene_frame_and_reg_residue(cb_neg_regs, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, reg_secret);
        if (written == 0U || !scan_for_selene_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_SIMD did not detect intentional SIMD canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_SIMD ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - SELENE_RESIDUE_WINDOW));
        }
    }
#endif

#if !SELENE_SANITIZER_NO_STACK_PROBE
    {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t gpr_secret = 0xD15EA5E5C0FFEE11ULL;
        uint64_t masked = gpr_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        written = capture_selene_frame_and_reg_residue(cb_neg_gpr, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, gpr_secret);
        if (written == 0U || !scan_for_selene_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_GPR did not detect intentional scratch GPR canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_GPR ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - SELENE_RESIDUE_WINDOW));
        }
    }
#endif

#if defined(__x86_64__) || defined(_M_X64)
    if (selene_tier_supported(SELENE_TIER_AVX2) && selene_set_tier("avx2") == 0) {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t ymm_secret = 0xA11CE5EED5AFEC0DULL;
        uint64_t masked = ymm_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_selene_frame_and_reg_residue(cb_neg_ymm_upper, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, ymm_secret);
        if (written == 0U || !scan_for_selene_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_YMMUpper did not detect upper YMM11 canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_YMMUpper ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - SELENE_RESIDUE_WINDOW));
        }
    }
    if (selene_tier_supported(SELENE_TIER_AVX512) && selene_set_tier("avx512") == 0) {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t zmm_secret = 0x512BEEF512CAFE77ULL;
        uint64_t masked = zmm_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_selene_frame_and_reg_residue(cb_neg_zmm_upper, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, zmm_secret);
        if (written == 0U || !scan_for_selene_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_ZMM27 did not detect ZMM27 canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_ZMM27 ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - SELENE_RESIDUE_WINDOW));
        }
    }
    (void)selene_set_tier_code(SELENE_TIER_AUTO);
#elif SELENE_ARM64_HAS_NEON_ASM
    if (selene_tier_supported(SELENE_TIER_ARM64)) {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t v11_secret = 0xA11CE5EED5AFEC0DULL;
        uint64_t masked = v11_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_selene_frame_and_reg_residue(cb_neg_neon_hi, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, v11_secret);
        if (written == 0U || !scan_for_selene_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_NEON_V11Hi did not detect v11.d[1] canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_NEON_V11Hi ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - SELENE_RESIDUE_WINDOW));
        }
    }
#endif
#endif
}

/* =========================================================================
 * 3. Direct Per-Kernel, Individual Public-API, cvp_work & Leech Residue Scans
 * ========================================================================= */

typedef struct {
    uint8_t dk_seed[64];
    uint8_t coins[33];
} public_api_ctx_t;

static uint8_t g_pk1[SELENE1_PUBLIC_KEY_SIZE];
static uint8_t g_ct1[SELENE1_CIPHERTEXT_SIZE];
static uint8_t g_pk3[SELENE3_PUBLIC_KEY_SIZE];
static uint8_t g_ct3[SELENE3_CIPHERTEXT_SIZE];
static uint8_t g_pk5[SELENE5_PUBLIC_KEY_SIZE];
static uint8_t g_ct5[SELENE5_CIPHERTEXT_SIZE];
static uint8_t g_pk_tmp[SELENE5_PUBLIC_KEY_SIZE];
static uint8_t g_ct_tmp[SELENE5_CIPHERTEXT_SIZE];
static uint8_t g_dk[64];
static uint8_t g_ss1[32];
static uint8_t g_ss2[32];
static selene1_pk_t g_epk1;
static selene1_sk_t g_esk1;
static selene1_pk_t g_epk1_tmp;
static selene1_sk_t g_esk1_tmp;
static selene3_pk_t g_epk3;
static selene3_sk_t g_esk3;
static selene3_pk_t g_epk3_tmp;
static selene3_sk_t g_esk3_tmp;
static selene5_pk_t g_epk5;
static selene5_sk_t g_esk5;
static selene5_pk_t g_epk5_tmp;
static selene5_sk_t g_esk5_tmp;

static uint16_t g_leech_w[24];
static uint16_t g_leech_noisy[24];
static volatile uint32_t g_leech_msg_out = 0U;

/* 21 Individual Public KEM Callbacks (7 per level across SELENE-1, SELENE-3, SELENE-5) */
static void cb_kem1_keygen_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene1_keygen_derand(g_pk_tmp, g_dk, ctx->dk_seed);
}
static void cb_kem1_pk_parse(const void *p) {
    (void)p;
    (void)selene1_pk_parse(&g_epk1_tmp, g_pk1);
}
static void cb_kem1_sk_expand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene1_sk_expand(&g_esk1_tmp, ctx->dk_seed);
}
static void cb_kem1_encaps_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene1_encaps_derand(g_ct_tmp, g_ss1, g_pk1, ctx->coins);
}
static void cb_kem1_encaps_pk_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene1_encaps_pk_derand(g_ct_tmp, g_ss1, &g_epk1, ctx->coins);
}
static void cb_kem1_decaps(const void *p) {
    (void)p;
    (void)selene1_decaps(g_ss2, g_ct1, &g_esk1);
}
static void cb_kem1_decaps_seed(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene1_decaps_seed(g_ss2, g_ct1, ctx->dk_seed);
}

static void cb_kem3_keygen_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene3_keygen_derand(g_pk_tmp, g_dk, ctx->dk_seed);
}
static void cb_kem3_pk_parse(const void *p) {
    (void)p;
    (void)selene3_pk_parse(&g_epk3_tmp, g_pk3);
}
static void cb_kem3_sk_expand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene3_sk_expand(&g_esk3_tmp, ctx->dk_seed);
}
static void cb_kem3_encaps_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene3_encaps_derand(g_ct_tmp, g_ss1, g_pk3, ctx->coins);
}
static void cb_kem3_encaps_pk_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene3_encaps_pk_derand(g_ct_tmp, g_ss1, &g_epk3, ctx->coins);
}
static void cb_kem3_decaps(const void *p) {
    (void)p;
    (void)selene3_decaps(g_ss2, g_ct3, &g_esk3);
}
static void cb_kem3_decaps_seed(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene3_decaps_seed(g_ss2, g_ct3, ctx->dk_seed);
}

static void cb_kem5_keygen_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene5_keygen_derand(g_pk_tmp, g_dk, ctx->dk_seed);
}
static void cb_kem5_pk_parse(const void *p) {
    (void)p;
    (void)selene5_pk_parse(&g_epk5_tmp, g_pk5);
}
static void cb_kem5_sk_expand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene5_sk_expand(&g_esk5_tmp, ctx->dk_seed);
}
static void cb_kem5_encaps_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene5_encaps_derand(g_ct_tmp, g_ss1, g_pk5, ctx->coins);
}
static void cb_kem5_encaps_pk_derand(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene5_encaps_pk_derand(g_ct_tmp, g_ss1, &g_epk5, ctx->coins);
}
static void cb_kem5_decaps(const void *p) {
    (void)p;
    (void)selene5_decaps(g_ss2, g_ct5, &g_esk5);
}
static void cb_kem5_decaps_seed(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    (void)selene5_decaps_seed(g_ss2, g_ct5, ctx->dk_seed);
}

static void cb_leech_encode_op(const void *p) {
    const uint32_t *msg_ptr = (const uint32_t *)p;
    selene_leech_encode_block(g_leech_w, *msg_ptr);
}

static void cb_leech_decode_op(const void *p) {
    (void)p;
    g_leech_msg_out = selene_leech_decode_block(g_leech_noisy);
}

static void cb_selftest_op(const void *p) {
    (void)p;
    (void)selene_selftest();
}

/* Direct Per-Kernel Buffers & Callbacks for All 10 selene_dispatch_* Kernels */
static SELENE_ALIGN64 uint64_t g_kern_kst[25];
static SELENE_ALIGN64 uint64_t g_kern_kst4[25][4];
static SELENE_ALIGN64 uint64_t g_kern_kst2[25][2];
static SELENE_ALIGN64 int16_t g_kern_pa[288];
static SELENE_ALIGN64 int16_t g_kern_pb[288];
static SELENE_ALIGN64 int16_t g_kern_pdst[288];
static SELENE_ALIGN64 uint8_t g_kern_cbd_in[144];
static SELENE_ALIGN64 uint8_t g_kern_packed[432];
static SELENE_ALIGN64 uint16_t g_kern_cvp_w[24];
static SELENE_ALIGN64 int32_t g_kern_cvp_work[512];
static volatile uint32_t g_kern_bad_out = 0U;

static void cb_kern_keccak1(const void *p) {
    (void)p;
    selene_dispatch_keccak_f1600(g_kern_kst);
}
static void cb_kern_keccak4(const void *p) {
    (void)p;
    selene_dispatch_keccak_f1600_x4(g_kern_kst4);
}
static void cb_kern_keccak2(const void *p) {
    (void)p;
    selene_dispatch_keccak_f1600_x2(g_kern_kst2);
}
static void cb_kern_ntt288(const void *p) {
    (void)p;
    selene_dispatch_ntt288(g_kern_pdst, g_kern_pa);
}
static void cb_kern_intt288(const void *p) {
    (void)p;
    selene_dispatch_intt288(g_kern_pdst, g_kern_pa);
}
static void cb_kern_poly_mul_acc(const void *p) {
    (void)p;
    selene_dispatch_poly_mul_acc(g_kern_pdst, g_kern_pa, g_kern_pb);
}
static void cb_kern_poly_add(const void *p) {
    (void)p;
    selene_dispatch_poly_add(g_kern_pdst, g_kern_pb);
}
static void cb_kern_cbd2(const void *p) {
    (void)p;
    selene_dispatch_cbd2(g_kern_pdst, g_kern_cbd_in);
}
static void cb_kern_pack_poly12(const void *p) {
    (void)p;
    selene_dispatch_pack_poly12(g_kern_packed, g_kern_pa);
}
static void cb_kern_unpack_poly12_strict(const void *p) {
    (void)p;
    g_kern_bad_out = selene_dispatch_unpack_poly12_strict(g_kern_pdst, g_kern_packed);
    g_kern_bad_out = 0U;
}
static void cb_kern_leech_cvp24_core(const void *p) {
    (void)p;
    selene_dispatch_leech_cvp24_core(g_kern_cvp_w, g_kern_cvp_work);
}

static void add_derived_kem_secrets(
    target_list_t *targets,
    uint8_t param_id,
    const uint8_t dk_seed[64],
    const uint8_t *pk_bytes,
    size_t pk_len,
    const uint8_t coins[33]) {
    static const uint8_t dom_g[11]  = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'G'};
    static const uint8_t dom_pk[12] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'P', 'K'};
    static const uint8_t dom_h[11]  = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'H'};
    selene_shake256_ctx xof;
    uint8_t g_out[64];
    uint8_t h_pk[32];
    uint8_t kr_out[64];

    /* Derived sigma = G(param_id, d)[32..63] */
    selene_shake256_init(&xof);
    selene_shake256_absorb(&xof, dom_g, sizeof(dom_g));
    selene_shake256_absorb(&xof, &param_id, 1U);
    selene_shake256_absorb(&xof, dk_seed, 32U);
    selene_shake256_squeeze(&xof, g_out, sizeof(g_out));
    targets_add_bytes(targets, &g_out[32], 32U);

    /* Derived k_bar = H(param_id, m, h_pk)[0..31] and r_coins (pke_coins) = H(...)[32..63] */
    selene_shake256_init(&xof);
    selene_shake256_absorb(&xof, dom_pk, sizeof(dom_pk));
    selene_shake256_absorb(&xof, &param_id, 1U);
    selene_shake256_absorb(&xof, pk_bytes, pk_len);
    selene_shake256_squeeze(&xof, h_pk, sizeof(h_pk));

    selene_shake256_init(&xof);
    selene_shake256_absorb(&xof, dom_h, sizeof(dom_h));
    selene_shake256_absorb(&xof, &param_id, 1U);
    selene_shake256_absorb(&xof, coins, 33U);
    selene_shake256_absorb(&xof, h_pk, sizeof(h_pk));
    selene_shake256_squeeze(&xof, kr_out, sizeof(kr_out));
    targets_add_bytes(targets, kr_out, sizeof(kr_out));

    selene_secure_wipe(&xof, sizeof(xof));
    selene_secure_wipe(g_out, sizeof(g_out));
    selene_secure_wipe(h_pk, sizeof(h_pk));
    selene_secure_wipe(kr_out, sizeof(kr_out));
}

static void test_direct_kernels_and_cvp_work_postconditions(
    const char *tier_name, uint64_t res[SELENE_TOTAL_WORDS]) {
    static target_list_t ktargets;
    size_t i, l, written;

    /* 1. cvp_work[196..511] immediate zeroization postcondition across EVERY tier
     *    (purec, avx2, avx512, arm64)! */
    for (i = 0U; i < 24U; i++) {
        g_kern_cvp_w[i] = (uint16_t)((317U + i * 131U) % (unsigned int)SELENE_Q);
    }
    for (i = 0U; i < 512U; i++) {
        g_kern_cvp_work[i] = (int32_t)0x13572468;
    }
    selene_dispatch_leech_cvp24_core(g_kern_cvp_w, g_kern_cvp_work);
    for (i = 196U; i < 512U; i++) {
        if (g_kern_cvp_work[i] != 0) {
            (void)fprintf(stderr,
                          "FAIL [%s] selene_dispatch_leech_cvp24_core left non-zero cvp_work[%zu] = 0x%08x\n",
                          tier_name, i, (unsigned int)g_kern_cvp_work[i]);
            g_zeroize_failures++;
            break;
        }
    }
    selene_secure_wipe(g_kern_cvp_work, sizeof(g_kern_cvp_work));
    selene_secure_wipe(g_kern_cvp_w, sizeof(g_kern_cvp_w));

    /* 2. Direct per-kernel 48 KiB stack + full SIMD/GPR residue probes across all 10
     *    $0-frame assembly kernels on active hardware SIMD tiers (avx2, avx512, arm64) */
    if (strcmp(tier_name, "purec") == 0) {
        return;
    }

    /* Kernel 1: selene_dispatch_keccak_f1600 */
    targets_init(&ktargets);
    for (i = 0U; i < 25U; i++) {
        g_kern_kst[i] = 0x517CC1B727220A95ULL ^ ((uint64_t)(i + 5U) * 0xBF58476D1CE4E5B9ULL);
        targets_add_word(&ktargets, g_kern_kst[i]);
    }
    written = capture_selene_frame_and_reg_residue(cb_kern_keccak1, NULL, res);
    for (i = 0U; i < 25U; i++) {
        targets_add_word(&ktargets, g_kern_kst[i]);
    }
    selene_secure_wipe(g_kern_kst, sizeof(g_kern_kst));
    assert_no_leak(tier_name, "selene_dispatch_keccak_f1600", written, res, &ktargets);

    /* Kernel 2: selene_dispatch_keccak_f1600_x4 (x86-64) or selene_dispatch_keccak_f1600_x2 (arm64) */
    if (strcmp(tier_name, "arm64") == 0) {
        targets_init(&ktargets);
        for (i = 0U; i < 25U; i++) {
            for (l = 0U; l < 2U; l++) {
                uint64_t v = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)(2U * i + l + 7U) * 0x94D049BB133111EBULL);
                g_kern_kst2[i][l] = v;
                targets_add_word(&ktargets, v);
            }
        }
        written = capture_selene_frame_and_reg_residue(cb_kern_keccak2, NULL, res);
        for (i = 0U; i < 25U; i++) {
            for (l = 0U; l < 2U; l++) {
                targets_add_word(&ktargets, g_kern_kst2[i][l]);
            }
        }
        selene_secure_wipe(g_kern_kst2, sizeof(g_kern_kst2));
        assert_no_leak(tier_name, "selene_dispatch_keccak_f1600_x2", written, res, &ktargets);
    } else {
        targets_init(&ktargets);
        for (i = 0U; i < 25U; i++) {
            for (l = 0U; l < 4U; l++) {
                uint64_t v = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)(4U * i + l + 7U) * 0x94D049BB133111EBULL);
                g_kern_kst4[i][l] = v;
                targets_add_word(&ktargets, v);
            }
        }
        written = capture_selene_frame_and_reg_residue(cb_kern_keccak4, NULL, res);
        for (i = 0U; i < 25U; i++) {
            for (l = 0U; l < 4U; l++) {
                targets_add_word(&ktargets, g_kern_kst4[i][l]);
            }
        }
        selene_secure_wipe(g_kern_kst4, sizeof(g_kern_kst4));
        assert_no_leak(tier_name, "selene_dispatch_keccak_f1600_x4", written, res, &ktargets);
    }

    /* Kernels 3..9: ntt288, intt288, poly_mul_acc, poly_add, cbd2, pack_poly12, unpack_poly12_strict */
    for (i = 0U; i < 288U; i++) {
        g_kern_pa[i] = (int16_t)(((i * 53U + 179U) % (unsigned int)(SELENE_Q - 1)) + 1U);
        g_kern_pb[i] = (int16_t)(((i * 97U + 431U) % (unsigned int)(SELENE_Q - 1)) + 1U);
        g_kern_pdst[i] = 0;
    }

    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pa, sizeof(g_kern_pa));
    written = capture_selene_frame_and_reg_residue(cb_kern_ntt288, NULL, res);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pdst, sizeof(g_kern_pdst));
    assert_no_leak(tier_name, "selene_dispatch_ntt288", written, res, &ktargets);

    memcpy(g_kern_pa, g_kern_pdst, sizeof(g_kern_pa));
    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pa, sizeof(g_kern_pa));
    written = capture_selene_frame_and_reg_residue(cb_kern_intt288, NULL, res);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pdst, sizeof(g_kern_pdst));
    assert_no_leak(tier_name, "selene_dispatch_intt288", written, res, &ktargets);

    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pa, sizeof(g_kern_pa));
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pb, sizeof(g_kern_pb));
    written = capture_selene_frame_and_reg_residue(cb_kern_poly_mul_acc, NULL, res);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pdst, sizeof(g_kern_pdst));
    assert_no_leak(tier_name, "selene_dispatch_poly_mul_acc", written, res, &ktargets);

    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pb, sizeof(g_kern_pb));
    written = capture_selene_frame_and_reg_residue(cb_kern_poly_add, NULL, res);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pdst, sizeof(g_kern_pdst));
    assert_no_leak(tier_name, "selene_dispatch_poly_add", written, res, &ktargets);

    for (i = 0U; i < 144U; i++) {
        g_kern_cbd_in[i] = (uint8_t)(((i * 13U + 0x37U) & 0x7FU) | 0x80U);
    }
    targets_init(&ktargets);
    targets_add_bytes(&ktargets, g_kern_cbd_in, sizeof(g_kern_cbd_in));
    written = capture_selene_frame_and_reg_residue(cb_kern_cbd2, NULL, res);
    selene_secure_wipe(g_kern_cbd_in, sizeof(g_kern_cbd_in));
    assert_no_leak(tier_name, "selene_dispatch_cbd2", written, res, &ktargets);

    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pa, sizeof(g_kern_pa));
    written = capture_selene_frame_and_reg_residue(cb_kern_pack_poly12, NULL, res);
    targets_add_bytes(&ktargets, g_kern_packed, sizeof(g_kern_packed));
    assert_no_leak(tier_name, "selene_dispatch_pack_poly12", written, res, &ktargets);

    memset(g_kern_pdst, 0, sizeof(g_kern_pdst));
    targets_init(&ktargets);
    targets_add_bytes(&ktargets, g_kern_packed, sizeof(g_kern_packed));
    written = capture_selene_frame_and_reg_residue(cb_kern_unpack_poly12_strict, NULL, res);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_pdst, sizeof(g_kern_pdst));
    assert_no_leak(tier_name, "selene_dispatch_unpack_poly12_strict", written, res, &ktargets);

    /* Kernel 10: selene_dispatch_leech_cvp24_core */
    for (i = 0U; i < 24U; i++) {
        g_kern_cvp_w[i] = (uint16_t)((317U + i * 131U) % (unsigned int)SELENE_Q);
    }
    memset(g_kern_cvp_work, 0, sizeof(g_kern_cvp_work));
    targets_init(&ktargets);
    targets_add_bytes(&ktargets, (const uint8_t *)g_kern_cvp_w, sizeof(g_kern_cvp_w));
    for (i = 0U; i < 12U; i++) {
        int32_t a = (int32_t)g_kern_cvp_w[2U * i];
        int32_t b = (int32_t)g_kern_cvp_w[2U * i + 1U];
        targets_add_word32_exact(&ktargets, (uint32_t)(a + b) << 2U);
        targets_add_word32_exact(&ktargets, (uint32_t)(a - b) << 2U);
    }
    written = capture_selene_frame_and_reg_residue(cb_kern_leech_cvp24_core, NULL, res);
    selene_secure_wipe(g_kern_cvp_w, sizeof(g_kern_cvp_w));
    selene_secure_wipe(g_kern_cvp_work, sizeof(g_kern_cvp_work));
    assert_no_leak(tier_name, "selene_dispatch_leech_cvp24_core", written, res, &ktargets);

    selene_secure_wipe(g_kern_pa, sizeof(g_kern_pa));
    selene_secure_wipe(g_kern_pb, sizeof(g_kern_pb));
    selene_secure_wipe(g_kern_pdst, sizeof(g_kern_pdst));
    selene_secure_wipe(g_kern_packed, sizeof(g_kern_packed));
}

static void build_selftest_kat0_targets(target_list_t *st_targets) {
    /* Exact hardcoded KAT #0 secrets inside cpu.c:selene_selftest(). */
    static const uint8_t shake256_abc_exp[32] = {
        0x48U, 0x33U, 0x66U, 0x60U, 0x13U, 0x60U, 0xa8U, 0x77U,
        0x1cU, 0x68U, 0x63U, 0x08U, 0x0cU, 0xc4U, 0x11U, 0x4dU,
        0x8dU, 0xb4U, 0x45U, 0x30U, 0xf8U, 0xf1U, 0xe1U, 0xeeU,
        0x4fU, 0x94U, 0xeaU, 0x37U, 0xe7U, 0x8bU, 0x57U, 0x39U
    };
    static const uint8_t kat_dk_seed[64] = {
        0x05U, 0x12U, 0x1fU, 0x2cU, 0x39U, 0x46U, 0x53U, 0x60U,
        0x6dU, 0x7aU, 0x87U, 0x94U, 0xa1U, 0xaeU, 0xbbU, 0xc8U,
        0xd5U, 0xe2U, 0xefU, 0xfcU, 0x09U, 0x16U, 0x23U, 0x30U,
        0x3dU, 0x4aU, 0x57U, 0x64U, 0x71U, 0x7eU, 0x8bU, 0x98U,
        0xa5U, 0xb2U, 0xbfU, 0xccU, 0xd9U, 0xe6U, 0xf3U, 0x00U,
        0x0dU, 0x1aU, 0x27U, 0x34U, 0x41U, 0x4eU, 0x5bU, 0x68U,
        0x75U, 0x82U, 0x8fU, 0x9cU, 0xa9U, 0xb6U, 0xc3U, 0xd0U,
        0xddU, 0xeaU, 0xf7U, 0x04U, 0x11U, 0x1eU, 0x2bU, 0x38U
    };
    static const uint8_t kat_coins[33] = {
        0x10U, 0x21U, 0x32U, 0x43U, 0x54U, 0x65U, 0x76U, 0x87U,
        0x98U, 0xa9U, 0xbaU, 0xcbU, 0xdcU, 0xedU, 0xfeU, 0x0fU,
        0x20U, 0x31U, 0x42U, 0x53U, 0x64U, 0x75U, 0x86U, 0x97U,
        0xa8U, 0xb9U, 0xcaU, 0xdbU, 0xecU, 0xfdU, 0x0eU, 0x1fU, 0x30U
    };
    static const uint8_t kat_ss_exp[32] = {
        0x24U, 0x16U, 0x85U, 0xd2U, 0x3eU, 0xc6U, 0x1bU, 0xa0U,
        0x22U, 0xfcU, 0x05U, 0xd4U, 0x8fU, 0x9eU, 0x0cU, 0x3cU,
        0x58U, 0x31U, 0x2fU, 0xaaU, 0x35U, 0x25U, 0x0cU, 0x1cU,
        0xccU, 0x85U, 0xe2U, 0x8dU, 0x59U, 0x11U, 0xf1U, 0x00U
    };
    static const uint8_t kat_rej_u0_exp[32] = {
        0x54U, 0xf2U, 0x59U, 0x3cU, 0xb3U, 0x62U, 0xf0U, 0x8aU,
        0x2cU, 0xf9U, 0x11U, 0xbeU, 0xeaU, 0x34U, 0x6dU, 0xc8U,
        0x92U, 0xc0U, 0x63U, 0xb1U, 0x9fU, 0x64U, 0x4dU, 0xf5U,
        0xf4U, 0xbaU, 0xa6U, 0x99U, 0xccU, 0x9dU, 0x0cU, 0x53U
    };

    targets_init(st_targets);
    targets_add_bytes(st_targets, shake256_abc_exp, sizeof(shake256_abc_exp));
    targets_add_bytes(st_targets, kat_dk_seed, sizeof(kat_dk_seed));
    targets_add_bytes(st_targets, kat_coins, 32U);
    targets_add_bytes(st_targets, kat_ss_exp, sizeof(kat_ss_exp));
    targets_add_bytes(st_targets, kat_rej_u0_exp, sizeof(kat_rej_u0_exp));

    (void)selene1_sk_expand(&g_esk1, kat_dk_seed);
    targets_add_bytes(st_targets, (const uint8_t *)g_esk1.s_hat, sizeof(g_esk1.s_hat));
    targets_add_bytes(st_targets, g_esk1.z, sizeof(g_esk1.z));
    selene1_sk_zeroize(&g_esk1);
}

static void test_public_api_across_tiers(uint64_t res[SELENE_TOTAL_WORDS]) {
    const char *tiers[8];
    size_t n_tiers = selene_available_tiers(tiers, 8U);
    static public_api_ctx_t ctx;
    static target_list_t targets1;
    static target_list_t targets3;
    static target_list_t targets5;
    static target_list_t leech_enc_targets;
    static target_list_t leech_dec_targets;
    static target_list_t selftest_targets;
    uint32_t leech_msg = 0x9D6B37U;
    size_t i, t;

    for (i = 0U; i < 64U; i++) {
        ctx.dk_seed[i] = (uint8_t)(((i * 29U + 17U) & 0x7FU) | 0x80U);
    }
    for (i = 0U; i < sizeof(ctx.coins); i++) {
        ctx.coins[i] = (uint8_t)(((i * 61U + 13U) & 0x7FU) | 0x80U);
    }
    ctx.coins[0] = (uint8_t)(leech_msg & 0xFFU);
    ctx.coins[1] = (uint8_t)((leech_msg >> 8U) & 0xFFU);
    ctx.coins[2] = (uint8_t)((leech_msg >> 16U) & 0xFFU);

    /* Pre-compute pk, epk, esk, ct and harvest targets (including derived sigma & r_coins/pke_coins) */
    targets_init(&targets1);
    targets_add_bytes(&targets1, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets1, ctx.coins, 32U);
    targets_add_word32_exact(&targets1, leech_msg);
    (void)selene1_keygen_derand(g_pk1, g_dk, ctx.dk_seed);
    (void)selene1_pk_parse(&g_epk1, g_pk1);
    (void)selene1_sk_expand(&g_esk1, g_dk);
    (void)selene1_encaps_pk_derand(g_ct1, g_ss1, &g_epk1, ctx.coins);
    targets_add_bytes(&targets1, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets1, (const uint8_t *)g_esk1.s_hat, sizeof(g_esk1.s_hat));
    targets_add_bytes(&targets1, g_esk1.z, sizeof(g_esk1.z));
    add_derived_kem_secrets(&targets1, 1U, ctx.dk_seed, g_pk1, sizeof(g_pk1), ctx.coins);

    targets_init(&targets3);
    targets_add_bytes(&targets3, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets3, ctx.coins, 32U);
    targets_add_word32_exact(&targets3, leech_msg);
    (void)selene3_keygen_derand(g_pk3, g_dk, ctx.dk_seed);
    (void)selene3_pk_parse(&g_epk3, g_pk3);
    (void)selene3_sk_expand(&g_esk3, g_dk);
    (void)selene3_encaps_pk_derand(g_ct3, g_ss1, &g_epk3, ctx.coins);
    targets_add_bytes(&targets3, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets3, (const uint8_t *)g_esk3.s_hat, sizeof(g_esk3.s_hat));
    targets_add_bytes(&targets3, g_esk3.z, sizeof(g_esk3.z));
    add_derived_kem_secrets(&targets3, 3U, ctx.dk_seed, g_pk3, sizeof(g_pk3), ctx.coins);

    targets_init(&targets5);
    targets_add_bytes(&targets5, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets5, ctx.coins, 32U);
    targets_add_word32_exact(&targets5, leech_msg);
    (void)selene5_keygen_derand(g_pk5, g_dk, ctx.dk_seed);
    (void)selene5_pk_parse(&g_epk5, g_pk5);
    (void)selene5_sk_expand(&g_esk5, g_dk);
    (void)selene5_encaps_pk_derand(g_ct5, g_ss1, &g_epk5, ctx.coins);
    targets_add_bytes(&targets5, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets5, (const uint8_t *)g_esk5.s_hat, sizeof(g_esk5.s_hat));
    targets_add_bytes(&targets5, g_esk5.z, sizeof(g_esk5.z));
    add_derived_kem_secrets(&targets5, 5U, ctx.dk_seed, g_pk5, sizeof(g_pk5), ctx.coins);

    /* Harvest Leech codeword, perturbed noisy torus coordinates, 32-bit T_i lifts, and cvp_work[0..195] */
    targets_init(&leech_enc_targets);
    targets_add_word32_exact(&leech_enc_targets, leech_msg);
    selene_leech_encode_block(g_leech_w, leech_msg);
    targets_add_bytes(&leech_enc_targets, (const uint8_t *)g_leech_w, sizeof(g_leech_w));

    targets_init(&leech_dec_targets);
    targets_add_bytes(&leech_dec_targets, (const uint8_t *)g_leech_w, sizeof(g_leech_w));
    for (i = 0U; i < 24U; i++) {
        g_leech_noisy[i] = (uint16_t)(((uint32_t)g_leech_w[i] + (uint32_t)(17U + i * 3U)) % (uint32_t)SELENE_Q);
    }
    targets_add_bytes(&leech_dec_targets, (const uint8_t *)g_leech_noisy, sizeof(g_leech_noisy));
    for (i = 0U; i < 12U; i++) {
        int32_t a = (int32_t)g_leech_noisy[2U * i];
        int32_t b = (int32_t)g_leech_noisy[2U * i + 1U];
        targets_add_word32_exact(&leech_dec_targets, (uint32_t)(a + b) << 2U);
        targets_add_word32_exact(&leech_dec_targets, (uint32_t)(a - b) << 2U);
    }
    memset(g_kern_cvp_work, 0, sizeof(g_kern_cvp_work));
    selene_leech_cvp24_core_purec(g_leech_noisy, g_kern_cvp_work);
    targets_add_bytes(&leech_dec_targets, (const uint8_t *)g_kern_cvp_work, 196U * sizeof(int32_t));
    selene_secure_wipe(g_kern_cvp_work, sizeof(g_kern_cvp_work));
    selene_zeroize(g_leech_w, sizeof(g_leech_w));

    selene_zeroize(g_dk, sizeof(g_dk));
    selene_zeroize(g_ss1, sizeof(g_ss1));
    selene_zeroize(g_ss2, sizeof(g_ss2));

    build_selftest_kat0_targets(&selftest_targets);

    for (t = 0U; t < n_tiers; t++) {
        static const struct {
            const char *name;
            selene_probe_cb_t fn;
        } kem1_probes[7] = {
            {"selene1_keygen_derand", cb_kem1_keygen_derand},
            {"selene1_pk_parse", cb_kem1_pk_parse},
            {"selene1_sk_expand", cb_kem1_sk_expand},
            {"selene1_encaps_derand", cb_kem1_encaps_derand},
            {"selene1_encaps_pk_derand", cb_kem1_encaps_pk_derand},
            {"selene1_decaps", cb_kem1_decaps},
            {"selene1_decaps_seed", cb_kem1_decaps_seed}
        };
        static const struct {
            const char *name;
            selene_probe_cb_t fn;
        } kem3_probes[7] = {
            {"selene3_keygen_derand", cb_kem3_keygen_derand},
            {"selene3_pk_parse", cb_kem3_pk_parse},
            {"selene3_sk_expand", cb_kem3_sk_expand},
            {"selene3_encaps_derand", cb_kem3_encaps_derand},
            {"selene3_encaps_pk_derand", cb_kem3_encaps_pk_derand},
            {"selene3_decaps", cb_kem3_decaps},
            {"selene3_decaps_seed", cb_kem3_decaps_seed}
        };
        static const struct {
            const char *name;
            selene_probe_cb_t fn;
        } kem5_probes[7] = {
            {"selene5_keygen_derand", cb_kem5_keygen_derand},
            {"selene5_pk_parse", cb_kem5_pk_parse},
            {"selene5_sk_expand", cb_kem5_sk_expand},
            {"selene5_encaps_derand", cb_kem5_encaps_derand},
            {"selene5_encaps_pk_derand", cb_kem5_encaps_pk_derand},
            {"selene5_decaps", cb_kem5_decaps},
            {"selene5_decaps_seed", cb_kem5_decaps_seed}
        };
        size_t p_idx, written;

        if (selene_set_tier(tiers[t]) != 0) {
            continue;
        }

        /* Direct per-kernel probes & cvp_work[196..511] postcondition */
        test_direct_kernels_and_cvp_work_postconditions(tiers[t], res);

        /* 7 separate SELENE-1 public API probes */
        for (p_idx = 0U; p_idx < 7U; p_idx++) {
            written = capture_selene_frame_and_reg_residue(kem1_probes[p_idx].fn, &ctx, res);
            selene1_sk_zeroize(&g_esk1_tmp);
            selene_zeroize(&g_epk1_tmp, sizeof(g_epk1_tmp));
            selene_zeroize(g_dk, sizeof(g_dk));
            selene_zeroize(g_ss1, sizeof(g_ss1));
            selene_zeroize(g_ss2, sizeof(g_ss2));
            assert_no_leak(tiers[t], kem1_probes[p_idx].name, written, res, &targets1);
        }

        /* 7 separate SELENE-3 public API probes */
        for (p_idx = 0U; p_idx < 7U; p_idx++) {
            written = capture_selene_frame_and_reg_residue(kem3_probes[p_idx].fn, &ctx, res);
            selene3_sk_zeroize(&g_esk3_tmp);
            selene_zeroize(&g_epk3_tmp, sizeof(g_epk3_tmp));
            selene_zeroize(g_dk, sizeof(g_dk));
            selene_zeroize(g_ss1, sizeof(g_ss1));
            selene_zeroize(g_ss2, sizeof(g_ss2));
            assert_no_leak(tiers[t], kem3_probes[p_idx].name, written, res, &targets3);
        }

        /* 7 separate SELENE-5 public API probes */
        for (p_idx = 0U; p_idx < 7U; p_idx++) {
            written = capture_selene_frame_and_reg_residue(kem5_probes[p_idx].fn, &ctx, res);
            selene5_sk_zeroize(&g_esk5_tmp);
            selene_zeroize(&g_epk5_tmp, sizeof(g_epk5_tmp));
            selene_zeroize(g_dk, sizeof(g_dk));
            selene_zeroize(g_ss1, sizeof(g_ss1));
            selene_zeroize(g_ss2, sizeof(g_ss2));
            assert_no_leak(tiers[t], kem5_probes[p_idx].name, written, res, &targets5);
        }

        /* Separate Leech encode & decode probes (scanning 32-bit T_i & cvp_work[0..195]) */
        written = capture_selene_frame_and_reg_residue(cb_leech_encode_op, &leech_msg, res);
        selene_zeroize(g_leech_w, sizeof(g_leech_w));
        assert_no_leak(tiers[t], "selene_leech_encode_block", written, res, &leech_enc_targets);

        written = capture_selene_frame_and_reg_residue(cb_leech_decode_op, NULL, res);
        if (g_leech_msg_out != leech_msg) {
            (void)fprintf(stderr, "FAIL [%s] selene_leech_decode_block decoded 0x%06x != 0x%06x\n",
                          tiers[t], (unsigned int)g_leech_msg_out, (unsigned int)leech_msg);
            g_zeroize_failures++;
        }
        g_leech_msg_out = 0U;
        assert_no_leak(tiers[t], "selene_leech_decode_block", written, res, &leech_dec_targets);

        written = capture_selene_frame_and_reg_residue(cb_selftest_op, NULL, res);
        assert_no_leak(tiers[t], "selene_selftest", written, res, &selftest_targets);
        printf("tier %-8s 21 public API fns, 10 kernels, cvp_work, Leech T_i & selftest zeroization ... OK\n",
               tiers[t]);
    }

    selene1_sk_zeroize(&g_esk1);
    selene3_sk_zeroize(&g_esk3);
    selene5_sk_zeroize(&g_esk5);
    selene_zeroize(&g_epk1, sizeof(g_epk1));
    selene_zeroize(&g_epk3, sizeof(g_epk3));
    selene_zeroize(&g_epk5, sizeof(g_epk5));
    selene_zeroize(g_leech_noisy, sizeof(g_leech_noisy));
}

int main(void) {
    static uint64_t residue_buf[SELENE_TOTAL_WORDS];

    (void)setvbuf(stdout, NULL, _IONBF, 0);

    test_zeroize_primitive();
    test_negative_controls(residue_buf);
    test_public_api_across_tiers(residue_buf);

    (void)selene_set_tier_code(SELENE_TIER_AUTO);
    if (g_zeroize_failures != 0) {
        (void)fprintf(stderr, "FAILED: %d zeroization check(s) failed.\n", g_zeroize_failures);
        return 1;
    }
    printf("ALL ZEROIZATION TESTS PASSED.\n");
    return 0;
}
