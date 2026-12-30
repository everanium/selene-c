/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef SELENE_ASM_ABI_H
#define SELENE_ASM_ABI_H

#if defined(__APPLE__)
#define SELENE_SYM(name) _##name
#else
#define SELENE_SYM(name) name
#endif

#if defined(__APPLE__) && (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#define SELENE_ASM_SEP %%
#else
#define SELENE_ASM_SEP ;
#endif

#if defined(__x86_64__) || defined(_M_X64)
#define SELENE_CET_BTI_LANDING .byte 0xf3, 0x0f, 0x1e, 0xfa SELENE_ASM_SEP
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#define SELENE_CET_BTI_LANDING hint #34 SELENE_ASM_SEP
#else
#define SELENE_CET_BTI_LANDING
#endif

#if defined(__ELF__)
#define SELENE_FUNC_START(name) \
    .globl SELENE_SYM(name) SELENE_ASM_SEP \
    .hidden SELENE_SYM(name) SELENE_ASM_SEP \
    .type SELENE_SYM(name), %function SELENE_ASM_SEP \
    .p2align 4 SELENE_ASM_SEP \
SELENE_SYM(name): SELENE_ASM_SEP \
    SELENE_CET_BTI_LANDING

#define SELENE_FUNC_END(name) \
    .size SELENE_SYM(name), .-SELENE_SYM(name)
#elif defined(__APPLE__)
#define SELENE_FUNC_START(name) \
    .globl SELENE_SYM(name) SELENE_ASM_SEP \
    .private_extern SELENE_SYM(name) SELENE_ASM_SEP \
    .p2align 4 SELENE_ASM_SEP \
SELENE_SYM(name): SELENE_ASM_SEP \
    SELENE_CET_BTI_LANDING

#define SELENE_FUNC_END(name)
#else
#define SELENE_FUNC_START(name) \
    .globl SELENE_SYM(name) SELENE_ASM_SEP \
    .p2align 4 SELENE_ASM_SEP \
SELENE_SYM(name): SELENE_ASM_SEP \
    SELENE_CET_BTI_LANDING

#define SELENE_FUNC_END(name)
#endif

#if defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#if defined(__APPLE__)
#define SELENE_ARM64_ADR(reg, sym) \
    adrp reg, SELENE_SYM(sym)@PAGE SELENE_ASM_SEP \
    add reg, reg, SELENE_SYM(sym)@PAGEOFF
#else
#define SELENE_ARM64_ADR(reg, sym) \
    adrp reg, SELENE_SYM(sym) SELENE_ASM_SEP \
    add reg, reg, :lo12:SELENE_SYM(sym)
#endif
#endif

#endif /* SELENE_ASM_ABI_H */
