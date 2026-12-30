# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.

CC           ?= gcc
AR           ?= ar
WARN_FLAGS   := -Wpedantic -Wall -Wextra -Wconversion -Wsign-conversion -Wshadow -Wvla \
                -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition \
                -Wcast-qual -Wcast-align -Wundef -Wformat=2 \
                -fstrict-aliasing -Wstrict-aliasing=2 -Werror
OPTFLAGS     ?= -O3
CFI_FLAGS    := $(shell if $(CC) -Werror -fcf-protection=full -x c -c /dev/null -o /dev/null 2>/dev/null; then echo -fcf-protection=full; elif $(CC) -Werror -mbranch-protection=standard -x c -c /dev/null -o /dev/null 2>/dev/null; then echo -mbranch-protection=standard; fi)
IAS_FLAGS    := $(shell printf '\043if defined(__clang__) && !defined(__apple_build_version__) && (__clang_major__ < 7)\nYES\n\043endif\n' | $(CC) -E - 2>/dev/null | grep -q YES && echo -fno-integrated-as)
CFLAGS       ?= -std=c99 $(WARN_FLAGS) $(OPTFLAGS) -fPIC -fvisibility=hidden $(CFI_FLAGS) $(IAS_FLAGS) -I.
ASFLAGS      ?= $(CFLAGS)
LDFLAGS      ?=
OS_LIBS      := $(shell uname -s | grep -Eq '^(MINGW|MSYS|CYGWIN)' && echo "-lbcrypt")
SO_LDFLAGS   := $(shell if [ "$$(uname -s)" = "Linux" ]; then echo "-Wl,-soname,libselene.so.0 -Wl,-z,relro -Wl,-z,now -Wl,-z,noexecstack"; fi)

LIB_C_SRCS := \
	constants.c \
	cpu.c \
	cpu_amd64.c \
	cpu_arm64.c \
	cpu_other.c \
	selene_purec.c \
	selene_amd64.c \
	selene_arm64.c \
	selene_other.c

LIB_ASM_SRCS := \
	selene_amd64.S \
	selene_arm64.S

LIB_OBJS := $(LIB_C_SRCS:.c=.o) $(LIB_ASM_SRCS:.S=.S.o)

SUPERCOP_SRCS := \
	supercop/crypto_kem/selene1/ref/kem.c \
	supercop/crypto_kem/selene3/ref/kem.c \
	supercop/crypto_kem/selene5/ref/kem.c

PQCLEAN_SRCS := \
	pqclean/crypto_kem/selene-1/clean/kem.c \
	pqclean/crypto_kem/selene-3/clean/kem.c \
	pqclean/crypto_kem/selene-5/clean/kem.c

.PHONY: all test test-supercop test-pqclean bench cross-kat lint static-check test-sanitizers test-qemu test-mingw clean

all: libselene.a libselene.so selene_test selene_zeroize_test

%.o: %.c selene.h selene_internal.h
	$(CC) $(CFLAGS) -c $< -o $@

%.S.o: %.S asm_abi.h
	$(CC) $(ASFLAGS) $(IAS_FLAGS) -c $< -o $@

libselene.a: $(LIB_OBJS)
	$(AR) rcs $@ $(LIB_OBJS)

libselene.so: $(LIB_OBJS)
	$(CC) $(CFLAGS) -shared $(SO_LDFLAGS) $(LDFLAGS) -o $@ $(LIB_OBJS) $(OS_LIBS)

selene_test.o: selene_test.c selene.h selene_internal.h $(SUPERCOP_SRCS) $(PQCLEAN_SRCS)
	$(CC) $(CFLAGS) -pthread -c $< -o $@

selene_test: selene_test.o libselene.a
	$(CC) $(CFLAGS) -pthread $(LDFLAGS) -o $@ selene_test.o libselene.a $(OS_LIBS)

selene_zeroize_test.o: selene_zeroize_test.c selene.h selene_internal.h
	$(CC) $(CFLAGS) -c $< -o $@

selene_zeroize_test: selene_zeroize_test.o libselene.a
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ selene_zeroize_test.o libselene.a $(OS_LIBS)

test-supercop:
	@for src in $(SUPERCOP_SRCS); do \
		$(CC) $(CFLAGS) -c $$src -o build_sc_chk.o || exit 1; \
		if command -v objdump >/dev/null 2>&1; then \
			if objdump -d --no-show-raw-insn build_sc_chk.o | awk '/^[[:space:]]*[0-9a-f]+:/ { if ($$2 ~ /^(div|divb|divw|divl|divq|idiv|idivb|idivw|idivl|idivq|udiv|sdiv|fdiv)$$/) { print; found=1 } } END { exit found ? 0 : 1 }'; then \
				rm -f build_sc_chk.o; echo "FAIL: hardware division in $$src"; exit 1; \
			fi; \
		fi; \
		rm -f build_sc_chk.o; \
		$(CC) $(CFLAGS) -DSUPERCOP_HAS_RANDOMBYTES -c $$src -o /dev/null || exit 1; \
	done

test-pqclean:
	@for src in $(PQCLEAN_SRCS); do \
		$(CC) $(CFLAGS) -c $$src -o build_pqc_chk.o || exit 1; \
		if command -v objdump >/dev/null 2>&1; then \
			if objdump -d --no-show-raw-insn build_pqc_chk.o | awk '/^[[:space:]]*[0-9a-f]+:/ { if ($$2 ~ /^(div|divb|divw|divl|divq|idiv|idivb|idivw|idivl|idivq|udiv|sdiv|fdiv)$$/) { print; found=1 } } END { exit found ? 0 : 1 }'; then \
				rm -f build_pqc_chk.o; echo "FAIL: hardware division in $$src"; exit 1; \
			fi; \
		fi; \
		rm -f build_pqc_chk.o; \
		$(CC) $(CFLAGS) -DPQCLEAN_HAS_RANDOMBYTES -c $$src -o /dev/null || exit 1; \
	done

test: libselene.so selene_test selene_zeroize_test test-supercop test-pqclean
	./selene_test
	./selene_zeroize_test
	@if [ -f scripts/audit_asm_epilogues.py ]; then CC="$(CC)" python3 scripts/audit_asm_epilogues.py; fi
	@if command -v readelf >/dev/null 2>&1 && [ -f libselene.so ]; then \
		readelf -lW libselene.so | grep -q "GNU_STACK" && ! readelf -lW libselene.so | grep "GNU_STACK" | grep -q "RWE" || { echo "FAIL: executable stack in libselene.so"; exit 1; }; \
		if [ "$$(uname -s)" = "Linux" ]; then \
			readelf -lW libselene.so | grep -q "GNU_RELRO" || { echo "FAIL: missing GNU_RELRO in libselene.so"; exit 1; }; \
			! readelf -d libselene.so | grep -q "TEXTREL" || { echo "FAIL: TEXTREL present in libselene.so"; exit 1; }; \
		fi; \
		if uname -m | grep -Eq '^(x86_64|amd64)$$'; then \
			readelf -n selene_amd64.S.o | grep -q "IBT" && readelf -n selene_amd64.S.o | grep -q "SHSTK" || { echo "FAIL: missing CET IBT/SHSTK in selene_amd64.S.o"; exit 1; }; \
		elif uname -m | grep -Eq '^(aarch64|arm64)$$'; then \
			readelf -n selene_arm64.S.o | grep -q "BTI" || { echo "FAIL: missing BTI in selene_arm64.S.o"; exit 1; }; \
		fi; \
	fi
	@if command -v nm >/dev/null 2>&1 && [ -f libselene.so ]; then \
		if [ "$$(uname -s)" = "Darwin" ]; then \
			bad_syms=$$(nm -gU libselene.so | awk '$$2 ~ /^[TWBDRV]$$/ {sub(/^_/, "", $$3); if ($$3 !~ /^_?selene[135]?_/) print $$3}'); \
		else \
			bad_syms=$$(nm -D --defined-only libselene.so | awk '$$2 ~ /^[TWBDRV]$$/ && $$3 !~ /^_?selene[135]?_/ && $$3 !~ /^(_init|_fini|__bss_start|_edata|_end)$$/ {print $$3}'); \
		fi; \
		if [ -n "$$bad_syms" ]; then echo "FAIL: unexpected exported symbols in libselene.so: $$bad_syms"; exit 1; fi; \
	fi
	@if command -v objdump >/dev/null 2>&1 && [ -f libselene.a ]; then \
		if objdump -d --no-show-raw-insn libselene.a | awk '/^[[:space:]]*[0-9a-f]+:/ { if ($$2 ~ /^(div|divb|divw|divl|divq|idiv|idivb|idivw|idivl|idivq|udiv|sdiv|fdiv|vdivps|vdivpd|vdivss|vdivsd)$$/) { print; found=1 } } END { exit found ? 0 : 1 }'; then \
			echo "FAIL: forbidden hardware division instruction in libselene.a"; exit 1; \
		fi; \
	fi

bench: selene_test
	./selene_test --bench

cross-kat:
	python3 scripts/verify_cross_kat.py

LINT_SRCS := $(LIB_C_SRCS) selene_test.c selene_zeroize_test.c $(SUPERCOP_SRCS) $(PQCLEAN_SRCS)
TIDY_CHECKS := -*,bugprone-*,cert-*,clang-analyzer-*,misc-*,performance-*,portability-*,security-*,-misc-include-cleaner,-bugprone-easily-swappable-parameters,-cert-msc32-c,-cert-msc51-cpp,-portability-no-assembler

lint static-check:
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -fanalyzer -fsyntax-only $(LINT_SRCS)
	clang-tidy --checks="$(TIDY_CHECKS)" --warnings-as-errors="*" $(LINT_SRCS) -- -std=c99 $(WARN_FLAGS) -I.
	cppcheck -j8 --force --enable=warning,style,performance,portability --inconclusive --std=c99 --error-exitcode=1 \
		--suppress=missingIncludeSystem --suppress=unusedFunction \
		--suppress=unmatchedSuppression --suppress=normalCheckLevelMaxBranches \
		--suppress=checkLevelNormal --suppress=checkersReport -I. .
	flawfinder --error-level=4 .

ALL_SRCS := $(LIB_C_SRCS) $(LIB_ASM_SRCS)

test-sanitizers:
	@mkdir -p build/san
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) selene_test.c -o build/san/test_gcc_asan && ./build/san/test_gcc_asan
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) selene_zeroize_test.c -o build/san/zero_gcc_asan && ./build/san/zero_gcc_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) selene_test.c -o build/san/test_clang_asan && ./build/san/test_clang_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer $(ALL_SRCS) selene_zeroize_test.c -o build/san/zero_clang_asan && ./build/san/zero_clang_asan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -pthread -fsanitize=memory -fno-omit-frame-pointer $(ALL_SRCS) selene_test.c -o build/san/test_clang_msan && ./build/san/test_clang_msan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=memory -fno-omit-frame-pointer $(ALL_SRCS) selene_zeroize_test.c -o build/san/zero_clang_msan && ./build/san/zero_clang_msan
	clang -std=c99 $(WARN_FLAGS) -I. -O2 -fsanitize=thread -pthread $(ALL_SRCS) selene_test.c -o build/san/test_clang_tsan && ./build/san/test_clang_tsan
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread $(ALL_SRCS) selene_test.c -o build/san/test_pthread
	valgrind --tool=helgrind --error-exitcode=1 ./build/san/test_pthread
	valgrind --tool=drd --error-exitcode=1 ./build/san/test_pthread
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 -pthread $(ALL_SRCS) selene_test.c -o build/san/test_vg
	gcc -std=c99 $(WARN_FLAGS) -I. -O2 $(ALL_SRCS) selene_zeroize_test.c -o build/san/zero_vg
	valgrind --tool=memcheck --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./build/san/test_vg
	valgrind --tool=memcheck --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./build/san/zero_vg
	@rm -f build/san/* && rmdir build/san build 2>/dev/null || true

test-qemu:
	@mkdir -p build/qemu
	aarch64-linux-gnu-gcc -std=c99 $(WARN_FLAGS) -I. -O3 -pthread -march=armv8-a -static $(LIB_C_SRCS) selene_arm64.S selene_test.c -o build/qemu/test_aarch64 && qemu-aarch64-static -cpu max ./build/qemu/test_aarch64
	aarch64-linux-gnu-gcc -std=c99 $(WARN_FLAGS) -I. -O3 -march=armv8-a -static $(LIB_C_SRCS) selene_arm64.S selene_zeroize_test.c -o build/qemu/zero_aarch64 && qemu-aarch64-static -cpu max ./build/qemu/zero_aarch64
	zig cc -target riscv64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_riscv64 && qemu-riscv64-static ./build/qemu/test_riscv64
	zig cc -target riscv64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_riscv64 && qemu-riscv64-static ./build/qemu/zero_riscv64
	zig cc -target s390x-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_s390x && qemu-s390x-static ./build/qemu/test_s390x
	zig cc -target s390x-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_s390x && qemu-s390x-static ./build/qemu/zero_s390x
	zig cc -target powerpc64le-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_ppc64le && qemu-ppc64le-static ./build/qemu/test_ppc64le
	zig cc -target powerpc64le-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_ppc64le && qemu-ppc64le-static ./build/qemu/zero_ppc64le
	zig cc -target arm-linux-musleabihf -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_arm && qemu-arm-static ./build/qemu/test_arm
	zig cc -target arm-linux-musleabihf -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_arm && qemu-arm-static ./build/qemu/zero_arm
	zig cc -target x86-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_i386 && qemu-i386-static ./build/qemu/test_i386
	zig cc -target x86-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_i386 && qemu-i386-static ./build/qemu/zero_i386
	zig cc -target mips64-linux-muslabi64 -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_mips64 && qemu-mips64-static ./build/qemu/test_mips64
	zig cc -target mips64-linux-muslabi64 -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_mips64 && qemu-mips64-static ./build/qemu/zero_mips64
	zig cc -target mips-linux-musleabi -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_mips && qemu-mips-static ./build/qemu/test_mips
	zig cc -target mips-linux-musleabi -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_mips && qemu-mips-static ./build/qemu/zero_mips
	zig cc -target loongarch64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -pthread -static $(LIB_C_SRCS) selene_test.c -o build/qemu/test_loongarch64 && qemu-loongarch64-static ./build/qemu/test_loongarch64
	zig cc -target loongarch64-linux-musl -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O2 -static $(LIB_C_SRCS) selene_zeroize_test.c -o build/qemu/zero_loongarch64 && qemu-loongarch64-static ./build/qemu/zero_loongarch64
	@rm -f build/qemu/* && rmdir build/qemu build 2>/dev/null || true

test-mingw:
	@mkdir -p build/mingw
	@if command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1; then \
		x86_64-w64-mingw32-gcc -std=c99 $(WARN_FLAGS) -I. -O3 $(LIB_C_SRCS) selene_amd64.S selene_test.c -lbcrypt -o build/mingw/selene_test.exe; \
		x86_64-w64-mingw32-gcc -std=c99 $(WARN_FLAGS) -I. -O3 $(LIB_C_SRCS) selene_amd64.S selene_zeroize_test.c -lbcrypt -o build/mingw/selene_zeroize_test.exe; \
	else \
		zig cc -target x86_64-windows-gnu -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O3 $(LIB_C_SRCS) selene_amd64.S selene_test.c -lbcrypt -o build/mingw/selene_test.exe; \
		zig cc -target x86_64-windows-gnu -std=c99 $(WARN_FLAGS) -I. -Wno-option-ignored -O3 $(LIB_C_SRCS) selene_amd64.S selene_zeroize_test.c -lbcrypt -o build/mingw/selene_zeroize_test.exe; \
	fi
	@if command -v wine64 >/dev/null 2>&1; then \
		wine64 build/mingw/selene_test.exe; \
		wine64 build/mingw/selene_zeroize_test.exe; \
	elif command -v wine >/dev/null 2>&1; then \
		wine build/mingw/selene_test.exe; \
		wine build/mingw/selene_zeroize_test.exe; \
	fi
	@rm -f build/mingw/* && rmdir build/mingw build 2>/dev/null || true

clean:
	rm -f $(LIB_OBJS) selene_test.o selene_zeroize_test.o \
	      libselene.a libselene.so selene_test selene_zeroize_test \
	      *.exe *.gcda *.gcno *.gcov coverage.info
	@rm -f build/san/* build/qemu/* build/mingw/* 2>/dev/null || true
	@rmdir build/san build/qemu build/mingw build 2>/dev/null || true
