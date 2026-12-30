#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.
"""Cross-language tier-by-tier KAT parity harness comparing Go (selene) and C (selene-c)."""

from __future__ import annotations

import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
import tempfile

C_REPO = Path(__file__).resolve().parent.parent


def _resolve_go_repo() -> Path:
    env_dir = os.environ.get("SELENE_GO_DIR")
    if env_dir:
        return Path(env_dir).resolve()
    names = ["selene"]
    derived = C_REPO.name.replace("selene-c", "selene")
    if derived not in names:
        names.append(derived)
    for name in names:
        candidates = [
            C_REPO / f"../{name}",
            C_REPO / f"../../{name}",
            C_REPO / f"../../go/src/{name}",
            C_REPO / f"../../../go/src/{name}",
            Path.home() / f"go/src/{name}",
        ]
        for cand in candidates:
            resolved = cand.resolve()
            if (resolved / "go.mod").exists():
                return resolved
    return (Path.home() / "go/src/selene").resolve()


GO_REPO = _resolve_go_repo()

GO_DUMPER_SRC = r"""package main

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"

	"github.com/everanium/selene"
)

type kemVec struct {
	level     int
	index     int
	ps        selene.ParamSet
	uBytes    int
	du        int
	dkSeedHex string
	coinsHex  string
}

var kemVectors = []kemVec{
	{
		1, 0, selene.SELENE1, 720, 10,
		"05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
		"102132435465768798a9bacbdcedfe0f2031425364758697a8b9cadbecfd0e1f30",
	},
	{
		1, 1, selene.SELENE1, 720, 10,
		"2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
		"45566778899aabbccddeef00112233445566778899aabbccddeeff102132435465",
	},
	{
		3, 0, selene.SELENE3, 1080, 10,
		"05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
		"18293a4b5c6d7e8fa0b1c2d3e4f5061728394a5b6c7d8e9fb0c1d2e3f405162738",
	},
	{
		3, 1, selene.SELENE3, 1080, 10,
		"2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
		"4d5e6f8091a2b3c4d5e6f708192a3b4c5d6e7f90a1b2c3d4e5f60718293a4b5c6d",
	},
	{
		5, 0, selene.SELENE5, 1728, 12,
		"05121f2c394653606d7a8794a1aebbc8d5e2effc091623303d4a5764717e8b98a5b2bfccd9e6f3000d1a2734414e5b6875828f9ca9b6c3d0ddeaf704111e2b38",
		"2031425364758697a8b9cadbecfd0e1f30415263748596a7b8c9daebfc0d1e2f40",
	},
	{
		5, 1, selene.SELENE5, 1728, 12,
		"2a3744515e6b7885929facb9c6d3e0edfa0714212e3b4855626f7c8996a3b0bdcad7e4f1fe0b1825323f4c596673808d9aa7b4c1cedbe8f5020f1c293643505d",
		"5566778899aabbccddeeff102132435465768798a9bacbdcedfe0f203142536475",
	},
}

type voronoiVec struct {
	name string
	w    [24]uint16
}

var voronoiVectors = []voronoiVec{
	{
		"w_tie_24way",
		[24]uint16{864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0, 864, 0},
	},
	{
		"w_tie_3way",
		[24]uint16{864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864, 864},
	},
	{
		"w_tie_antipodal_facet",
		[24]uint16{864, 0, 864, 0, 864, 0, 865, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
	},
	{
		"w_tie_cross_parity",
		[24]uint16{1296, 864, 2161, 1729, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0, 432, 0},
	},
	{
		"w_tie_crosscol_zflip",
		[24]uint16{0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1929, 200, 0, 0, 1929, 200, 0, 0, 1729, 0, 0, 0, 3456, 1729},
	},
}

func printHex(label string, b []byte) {
	fmt.Printf("%s=%s\n", label, hex.EncodeToString(b))
}

func mustDecodeHex(s string) []byte {
	b, err := hex.DecodeString(s)
	if err != nil {
		panic(err)
	}
	return b
}

func xorshift64(st *uint64) uint64 {
	x := *st
	x ^= x << 13
	x ^= x >> 7
	x ^= x << 17
	*st = x
	return x
}

func main() {
	tier := ""
	fullMode := false
	for _, arg := range os.Args[1:] {
		if arg == "--full" {
			fullMode = true
		} else if arg != "--local-go" && tier == "" {
			tier = arg
		}
	}
	if tier != "" {
		if tier == "purec" {
			tier = "purego"
		}
		if err := selene.SetTier(tier); err != nil {
			fmt.Fprintf(os.Stderr, "Unsupported tier: %s (%v)\n", tier, err)
			os.Exit(2)
		}
	}

	for _, tv := range voronoiVectors {
		w := tv.w
		m24 := selene.LeechDecodeBlock(&w)
		fmt.Printf("VORONOI_%s=%06x\n", tv.name, m24)
	}

	for _, v := range kemVectors {
		dkSeed := mustDecodeHex(v.dkSeedHex)
		coins := mustDecodeHex(v.coinsHex)

		pk, dkOut, err := selene.KeyGenDerand(v.ps, dkSeed)
		if err != nil {
			panic(err)
		}
		ct, ss, err := selene.EncapsDerand(v.ps, pk, coins)
		if err != nil {
			panic(err)
		}
		ssDec, err := selene.DecapsFromSeed(v.ps, dkOut, ct)
		if err != nil || !bytes.Equal(ss, ssDec) {
			panic("Go DecapsFromSeed mismatch")
		}

		ctU0 := append([]byte(nil), ct...)
		ctU0[0] ^= 0x01
		rejU0, err := selene.DecapsFromSeed(v.ps, dkOut, ctU0)
		if err != nil {
			panic(err)
		}

		ctUTrail := append([]byte(nil), ct...)
		if v.du == 12 {
			ctUTrail[0] = 0x81
			ctUTrail[1] = (ctUTrail[1] & 0xF0) | 0x0D
		} else {
			ctUTrail[v.uBytes-1] ^= 0x80
		}
		rejUTrail, err := selene.DecapsFromSeed(v.ps, dkOut, ctUTrail)
		if err != nil {
			panic(err)
		}

		ctVTail := append([]byte(nil), ct...)
		ctVTail[len(ctVTail)-1] ^= 0x01
		rejVTail, err := selene.DecapsFromSeed(v.ps, dkOut, ctVTail)
		if err != nil {
			panic(err)
		}

		pkSum := sha256.Sum256(pk)
		ctSum := sha256.Sum256(ct)
		printHex(fmt.Sprintf("SELENE%d_%d_PK_SHA256", v.level, v.index), pkSum[:])
		printHex(fmt.Sprintf("SELENE%d_%d_CT_SHA256", v.level, v.index), ctSum[:])
		printHex(fmt.Sprintf("SELENE%d_%d_SS", v.level, v.index), ss)
		printHex(fmt.Sprintf("SELENE%d_%d_REJ_U0", v.level, v.index), rejU0)
		printHex(fmt.Sprintf("SELENE%d_%d_REJ_UTRAIL", v.level, v.index), rejUTrail)
		printHex(fmt.Sprintf("SELENE%d_%d_REJ_VTAIL", v.level, v.index), rejVTail)
	}

	if fullMode {
		rng := uint64(0x5E1E4ECFA0002026)
		seed := make([]byte, 64)
		coins := make([]byte, 33)
		for t := 0; t < 12; t++ {
			ps := selene.SELENE1
			if t >= 4 && t < 8 {
				ps = selene.SELENE3
			} else if t >= 8 {
				ps = selene.SELENE5
			}
			for i := range seed {
				seed[i] = byte(xorshift64(&rng) & 0xFF)
			}
			for i := range coins {
				coins[i] = byte(xorshift64(&rng) & 0xFF)
			}
			pk, _, err := selene.KeyGenDerand(ps, seed)
			if err != nil {
				panic(err)
			}
			ct, ss, err := selene.EncapsDerand(ps, pk, coins)
			if err != nil {
				panic(err)
			}
			pkSum := sha256.Sum256(pk)
			ctSum := sha256.Sum256(ct)
			printHex(fmt.Sprintf("FULL_RND_%d_PK_SHA256", t), pkSum[:])
			printHex(fmt.Sprintf("FULL_RND_%d_CT_SHA256", t), ctSum[:])
			printHex(fmt.Sprintf("FULL_RND_%d_SS", t), ss)
		}
	}

	fmt.Printf("_meta_tier=%s\n", selene.Tier())
	fmt.Printf("_meta_tier_code=%d\n", selene.TierCode())
}
"""


def parse_kv(output: str) -> dict[str, str]:
    res = {}
    for line in output.splitlines():
        line = line.strip()
        if "=" in line:
            k, v = line.split("=", 1)
            res[k] = v
    return res


def check_introspection(label: str, tier: str, go_map: dict[str, str], c_map: dict[str, str]) -> bool:
    exp_go_tier = "purego" if tier == "purec" else tier
    exp_c_tier = tier
    if go_map.get("_meta_tier") != exp_go_tier or c_map.get("_meta_tier") != exp_c_tier:
        print(
            f"FAIL [{label}] Tier introspection mismatch: Go={go_map.get('_meta_tier')} C={c_map.get('_meta_tier')}",
            file=sys.stderr,
        )
        return False
    if "_meta_tier_code" not in go_map or "_meta_tier_code" not in c_map:
        print(f"FAIL [{label}] TierCode missing", file=sys.stderr)
        return False
    if go_map.get("_meta_tier_code") != c_map.get("_meta_tier_code"):
        print(
            f"FAIL [{label}] TierCode mismatch: Go={go_map.get('_meta_tier_code')} C={c_map.get('_meta_tier_code')}",
            file=sys.stderr,
        )
        return False
    return True


def strip_meta(kv: dict[str, str]) -> dict[str, str]:
    return {k: v for k, v in kv.items() if not k.startswith("_meta_")}


def compare_maps(label: str, go_map: dict[str, str], c_map: dict[str, str]) -> bool:
    if set(go_map.keys()) != set(c_map.keys()):
        missing_c = sorted(set(go_map.keys()) - set(c_map.keys()))
        extra_c = sorted(set(c_map.keys()) - set(go_map.keys()))
        print(f"FAIL [{label}] Key set mismatch: missing_in_C={missing_c}, extra_in_C={extra_c}", file=sys.stderr)
        return False
    for k, go_val in go_map.items():
        c_val = c_map.get(k)
        if c_val != go_val:
            print(f"FAIL [{label}] {k}:\n  Go = {go_val[:128]}\n  C  = {(c_val or '')[:128]}", file=sys.stderr)
            return False
    return True


def detect_go_directive() -> str:
    if (GO_REPO / "go.mod").exists():
        txt = (GO_REPO / "go.mod").read_text(encoding="utf-8")
        m = re.search(r"^go\s+(\S+)\s*$", txt, flags=re.M)
        if m:
            return m.group(1)
    return "1.24"


def main() -> int:
    local_go_exists = (GO_REPO / "go.mod").exists()
    use_local_go = ("--local-go" in sys.argv[1:]) or local_go_exists
    if not local_go_exists and "--local-go" in sys.argv[1:]:
        print(f"SKIP: Requested --local-go, but {GO_REPO} was not found.")
        return 0
    if not local_go_exists and not shutil.which("go"):
        print(f"SKIP: Go reference repo {GO_REPO} not found.")
        return 0

    full_mode = "--full" in sys.argv[1:]
    full_args = ["--full"] if full_mode else []

    go_runs: dict[str, dict[str, str]] = {}
    c_runs: dict[str, dict[str, str]] = {}

    host_mach = platform.machine().lower()
    is_arm64_host = host_mach in ("aarch64", "arm64")
    is_x86_host = host_mach in ("x86_64", "amd64")

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp = Path(tmpdir)
        make_cmd = ["make", "-C", str(C_REPO)]
        if not sys.platform.startswith(("win", "cygwin", "msys")) and "MSYSTEM" not in os.environ:
            make_cmd.append("OS_LIBS=")
        make_cmd.append("selene_test")
        subprocess.run(make_cmd, check=True)
        c_bin_native = C_REPO / "selene_test"

        go_mod_dir = tmp / "godump"
        go_mod_dir.mkdir()
        go_ver = detect_go_directive()
        replace_line = f"replace github.com/everanium/selene => {GO_REPO}\n" if use_local_go else ""
        (go_mod_dir / "go.mod").write_text(
            f"module godump\n\ngo {go_ver}\n\n"
            f"require github.com/everanium/selene v0.1.0\n\n"
            f"{replace_line}",
            encoding="utf-8",
        )
        if use_local_go and (GO_REPO / "go.sum").exists():
            shutil.copy(GO_REPO / "go.sum", go_mod_dir / "go.sum")
        (go_mod_dir / "main.go").write_text(GO_DUMPER_SRC, encoding="utf-8")

        tidy_proc = subprocess.run(["go", "mod", "tidy"], cwd=go_mod_dir, capture_output=True, text=True)
        if tidy_proc.returncode != 0 and not use_local_go and local_go_exists:
            (go_mod_dir / "go.mod").write_text(
                (go_mod_dir / "go.mod").read_text(encoding="utf-8")
                + f"replace github.com/everanium/selene => {GO_REPO}\n",
                encoding="utf-8",
            )
            if (GO_REPO / "go.sum").exists():
                shutil.copy(GO_REPO / "go.sum", go_mod_dir / "go.sum")
            subprocess.run(["go", "mod", "tidy"], cwd=go_mod_dir, check=True)
        elif tidy_proc.returncode != 0:
            if not local_go_exists:
                print(f"SKIP: Go module github.com/everanium/selene not yet published and local {GO_REPO} absent.")
                return 0
            sys.stderr.write(tidy_proc.stderr)
            return 1

        go_bin_native = tmp / "godump_native"
        subprocess.run(["go", "build", "-o", str(go_bin_native), "."], cwd=go_mod_dir, check=True)

        if is_arm64_host:
            native_arch = "aarch64"
            native_tiers = ["purec", "arm64"]
        elif is_x86_host:
            native_arch = "x86_64"
            native_tiers = ["purec", "avx2", "avx512"]
        else:
            native_arch = host_mach
            native_tiers = ["purec"]

        for tier in native_tiers:
            c_proc = subprocess.run([str(c_bin_native), "--dump-kat", tier, *full_args], capture_output=True, text=True)
            if c_proc.returncode == 2:
                print(f"SKIP tier {tier} (not supported on current CPU)")
                continue
            assert c_proc.returncode == 0, c_proc.stderr
            go_proc = subprocess.run([str(go_bin_native), tier, *full_args], capture_output=True, text=True)
            if go_proc.returncode == 2:
                go_proc = subprocess.run([str(go_bin_native), "purego", *full_args], capture_output=True, text=True, check=True)
                c_map = strip_meta(parse_kv(c_proc.stdout))
                go_map = strip_meta(parse_kv(go_proc.stdout))
                if not compare_maps(f"{native_arch}/{tier} vs Go/purego", go_map, c_map):
                    return 1
                c_runs[f"{native_arch}/{tier}"] = c_map
                print(f"PASS [{native_arch:7s} tier={tier:8s}]: {len(c_map)} KAT vectors 100% identical to Go oracle")
                continue
            assert go_proc.returncode == 0, go_proc.stderr

            c_raw = parse_kv(c_proc.stdout)
            go_raw = parse_kv(go_proc.stdout)
            if not check_introspection(f"{native_arch}/{tier}", tier, go_raw, c_raw):
                return 1
            c_map = strip_meta(c_raw)
            go_map = strip_meta(go_raw)
            if not compare_maps(f"{native_arch}/{tier}", go_map, c_map):
                return 1
            go_label = f"{native_arch}/{'purego' if tier == 'purec' else tier}"
            c_label = f"{native_arch}/{tier}"
            go_runs[go_label] = go_map
            c_runs[c_label] = c_map
            print(f"PASS [{native_arch:7s} tier={tier:8s}]: {len(go_map)} KAT vectors + introspection checks 100% identical")

        # Also verify standalone PQClean and SUPERCOP arms against Go purego oracle
        ref_go_map = next(iter(go_runs.values()))
        for pkg_arm in ("pqclean", "supercop"):
            c_pkg = subprocess.run(
                [str(c_bin_native), "--dump-kat", pkg_arm, *full_args],
                capture_output=True, text=True, check=True,
            )
            c_pkg_map = strip_meta(parse_kv(c_pkg.stdout))
            if not compare_maps(f"{native_arch}/{pkg_arm}", ref_go_map, c_pkg_map):
                return 1
            c_runs[f"{native_arch}/{pkg_arm}"] = c_pkg_map
            print(f"PASS [{native_arch:7s} arm ={pkg_arm:8s}]: {len(c_pkg_map)} KAT vectors 100% identical to Go oracle")

        c_srcs = [
            "constants.c", "cpu.c", "cpu_amd64.c", "cpu_arm64.c", "cpu_other.c",
            "selene_purec.c", "selene_amd64.c", "selene_arm64.c", "selene_other.c",
            "selene_test.c",
        ]

        if not is_arm64_host and shutil.which("aarch64-linux-gnu-gcc") and shutil.which("qemu-aarch64-static"):
            c_bin_arm64 = tmp / "selene_test_arm64"
            subprocess.run(
                [
                    "aarch64-linux-gnu-gcc", "-std=c99", "-O3", "-march=armv8-a", "-pthread", "-static",
                    "-I", str(C_REPO),
                    *[str(C_REPO / s) for s in c_srcs],
                    str(C_REPO / "selene_arm64.S"),
                    "-o", str(c_bin_arm64),
                ],
                check=True,
            )
            go_bin_arm64 = tmp / "godump_arm64"
            env = dict(os.environ, GOOS="linux", GOARCH="arm64", CGO_ENABLED="0")
            subprocess.run(["go", "build", "-o", str(go_bin_arm64), "."], cwd=go_mod_dir, env=env, check=True)

            for tier in ["purec", "arm64"]:
                c_proc = subprocess.run(
                    ["qemu-aarch64-static", "-cpu", "max", str(c_bin_arm64), "--dump-kat", tier, *full_args],
                    capture_output=True, text=True, check=True,
                )
                go_proc = subprocess.run(
                    ["qemu-aarch64-static", "-cpu", "max", str(go_bin_arm64), tier, *full_args],
                    capture_output=True, text=True,
                )
                if go_proc.returncode == 2:
                    go_proc = subprocess.run(
                        ["qemu-aarch64-static", "-cpu", "max", str(go_bin_arm64), "purego", *full_args],
                        capture_output=True, text=True, check=True,
                    )
                    c_map = strip_meta(parse_kv(c_proc.stdout))
                    go_map = strip_meta(parse_kv(go_proc.stdout))
                    if not compare_maps(f"aarch64/{tier}", go_map, c_map):
                        return 1
                    c_runs[f"aarch64/{tier}"] = c_map
                    print(f"PASS [aarch64 tier={tier:8s}]: {len(c_map)} KAT vectors 100% identical to Go oracle")
                    continue
                assert go_proc.returncode == 0, go_proc.stderr
                c_raw = parse_kv(c_proc.stdout)
                go_raw = parse_kv(go_proc.stdout)
                if not check_introspection(f"aarch64/{tier}", tier, go_raw, c_raw):
                    return 1
                c_map = strip_meta(c_raw)
                go_map = strip_meta(go_raw)
                if not compare_maps(f"aarch64/{tier}", go_map, c_map):
                    return 1
                go_label = f"aarch64/{'purego' if tier == 'purec' else tier}"
                c_label = f"aarch64/{tier}"
                go_runs[go_label] = go_map
                c_runs[c_label] = c_map
                print(f"PASS [aarch64 tier={tier:8s}]: {len(go_map)} KAT vectors + introspection checks 100% identical")

        s390x_cc = None
        if shutil.which("s390x-linux-gnu-gcc"):
            s390x_cc = ["s390x-linux-gnu-gcc", "-std=c99", "-O2", "-pthread", "-static"]
        elif shutil.which("zig"):
            s390x_cc = ["zig", "cc", "-target", "s390x-linux-musl", "-std=c99", "-O2", "-pthread", "-static"]

        if s390x_cc is not None and shutil.which("qemu-s390x-static"):
            c_bin_s390x = tmp / "selene_test_s390x"
            subprocess.run(
                [
                    *s390x_cc, "-I", str(C_REPO),
                    *[str(C_REPO / s) for s in c_srcs],
                    "-o", str(c_bin_s390x),
                ],
                check=True,
            )
            go_bin_s390x = tmp / "godump_s390x"
            env = dict(os.environ, GOOS="linux", GOARCH="s390x", CGO_ENABLED="0")
            subprocess.run(["go", "build", "-o", str(go_bin_s390x), "."], cwd=go_mod_dir, env=env, check=True)

            c_proc = subprocess.run(
                ["qemu-s390x-static", str(c_bin_s390x), "--dump-kat", "purec", *full_args],
                capture_output=True, text=True, check=True,
            )
            go_proc = subprocess.run(
                ["qemu-s390x-static", str(go_bin_s390x), "purec", *full_args],
                capture_output=True, text=True, check=True,
            )
            c_raw = parse_kv(c_proc.stdout)
            go_raw = parse_kv(go_proc.stdout)
            if not check_introspection("s390x/purec", "purec", go_raw, c_raw):
                return 1
            c_map = strip_meta(c_raw)
            go_map = strip_meta(go_raw)
            if not compare_maps("s390x/purec", go_map, c_map):
                return 1
            go_runs["s390x/purego"] = go_map
            c_runs["s390x/purec"] = c_map
            print(f"PASS [s390x   tier=purec   ]: {len(go_map)} KAT vectors + introspection checks 100% identical (Big-Endian)")

    print("\n--- Cross-Language Cartesian Product Matrix Check: Go[tier_A] x C[tier_B] ---")
    pairs_checked = 0
    for go_label, go_map in go_runs.items():
        for c_label, c_map in c_runs.items():
            if not compare_maps(f"Matrix Go[{go_label}] <-> C[{c_label}]", go_map, c_map):
                return 1
            pairs_checked += 1
            print(f"PASS Matrix Pair [{pairs_checked:2d}]: Go[{go_label:16s}] <-> C[{c_label:16s}] ({len(go_map)} KAT vectors)")

    print(
        f"\nALL CROSS-LANGUAGE GO <-> C KAT CHECKS PASSED "
        f"({len(go_runs)} Go tiers x {len(c_runs)} C tiers = {pairs_checked} matrix pairs)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
