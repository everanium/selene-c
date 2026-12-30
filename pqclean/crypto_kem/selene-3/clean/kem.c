/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(SELENE_EMBEDDED_IN_TEST) && !defined(_WIN32)
#ifndef _DEFAULT_SOURCE
#define _DEFAULT_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _BSD_SOURCE
#define _BSD_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#endif

#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "api.h"

#if !defined(SELENE_EMBEDDED_IN_TEST) && !defined(PQCLEAN_HAS_RANDOMBYTES)
#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <bcrypt.h>
#if defined(_MSC_VER)
#pragma comment(lib, "bcrypt.lib")
#endif
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
/* arc4random_buf via <stdlib.h> */
#else
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#if defined(__linux__) && defined(__has_include)
#if __has_include(<sys/random.h>)
#include <sys/random.h>
#define PQC_SELENE3_HAS_SYS_RANDOM 1
#endif
#endif
#endif
#endif

#if defined(PQCLEAN_HAS_RANDOMBYTES)
extern int randombytes(uint8_t *output, size_t n);
#endif

#define PQC_SELENE3_Q                  3457
#define PQC_SELENE3_TWO_Q              6914
#define PQC_SELENE3_FOUR_Q             13828
#define PQC_SELENE3_N                  288U
#define PQC_SELENE3_HALF_N             144U
#define PQC_SELENE3_LEECH_BLOCKS       11U
#define PQC_SELENE3_V_COEFFS           264U
#define PQC_SELENE3_SHAKE256_RATE      136U
#define PQC_SELENE3_INF_I32            0x58000000
#define PQC_SELENE3_BARRETT_MULT26     19412ULL
#define PQC_SELENE3_BARRETT_SHIFT26    26U
#define PQC_SELENE3_SPLITRANK_MULT36   19878357ULL
#define PQC_SELENE3_SPLITRANK_SHIFT36  36U
#define PQC_SELENE3_NTT_OMEGA6         723
#define PQC_SELENE3_NTT_OMEGA3         722
#define PQC_SELENE3_NTT_INV3           2305
#define PQC_SELENE3_NTT_INV_DIFF_OMEGA6 1823

typedef struct {
    uint8_t row_idx;
    uint8_t nbits;
    uint8_t entries[24];
} pqc_selene3_m24_row_t;

static const uint64_t pqc_selene3_keccak_rc[24] = {
    0x0000000000000001ULL, 0x0000000000008082ULL, 0x800000000000808aULL, 0x8000000080008000ULL,
    0x000000000000808bULL, 0x0000000080000001ULL, 0x8000000080008081ULL, 0x8000000000008009ULL,
    0x000000000000008aULL, 0x0000000000000088ULL, 0x0000000080008009ULL, 0x000000008000000aULL,
    0x000000008000808bULL, 0x800000000000008bULL, 0x8000000000008089ULL, 0x8000000000008003ULL,
    0x8000000000008002ULL, 0x8000000000000080ULL, 0x000000000000800aULL, 0x800000008000000aULL,
    0x8000000080008081ULL, 0x8000000000008080ULL, 0x0000000080000001ULL, 0x8000000080008008ULL
};

static const int16_t pqc_selene3_ntt_lo_r2[15] = {
    2997, 3100, 395, 2955, 2802, 639, 455, 641, 2496, 2827, 87, 64, 3086, 800, 548
};

static const int16_t pqc_selene3_ntt_hi_r2[15] = {
    3209, 1164, 2111, 2758, 541, 3362, 1577, 2782, 834, 205, 54, 1351, 1081, 1331, 1413
};

static const int16_t pqc_selene3_ntt_lo_r3[64][2] = {
    {1950, 3257}, {2851,  794}, {1820,  594}, {2200,  200},
    {2164, 2118}, {2008, 1202}, { 176, 3320}, {2796, 1339},
    {2888, 2260}, {3453,   16}, {2465, 2276}, {1840, 1197},
    {2627,  957}, {1428, 3011}, {1530,  511}, {3407, 2500},
    {2401, 1982}, {2385, 1460}, {2264, 2422}, { 553, 1593},
    { 509, 3263}, {2769, 3192}, { 333,  265}, {1438,  558},
    { 936, 1475}, {1780, 1788}, {2226, 1195}, {2574, 1864},
    {1083,  966}, { 628,  286}, { 428, 3420}, {2114, 2552},
    {1727, 2595}, {1177, 2529}, { 179,  928}, {2434, 2515},
    { 690, 2491}, {3085,  104}, {1508, 2815}, { 169,  905},
    { 323,  619}, {  66,  899}, {  67, 1032}, {  24,  576},
    {1910,  965}, {2777, 2619}, {2540,  838}, {2788, 1608},
    {2935, 2838}, {  71, 1584}, { 753,   61}, { 293, 2881},
    {1191, 1111}, {2309,  787}, { 825, 3053}, {2411, 1704},
    { 300,  118}, {3133, 1266}, {2227, 2191}, { 637, 1300},
    { 280, 2346}, {1803, 1229}, {2616, 2053}, { 770, 1753}
};

static const int16_t pqc_selene3_ntt_hi_r3[64][2] = {
    {3166, 1713}, { 484, 2637}, {2494,  893}, {2065, 1744},
    { 177,  216}, {  62,  387}, {1548,  603}, {2593, 3241},
    { 888,  348}, {2479, 2352}, {2903, 2700}, { 470, 3109},
    {1028, 2399}, {3446,  121}, { 729, 2520}, {1603, 1058},
    {3431,  676}, {1964, 2741}, {1889,  697}, {1657,  791},
    {1944,  635}, {2602, 1598}, {3092, 1859}, {1777, 1488},
    {1123, 2781}, {1589, 1311}, {2294,  882}, {2224, 2666},
    { 557, 2576}, {3132, 1915}, { 351, 2206}, {2396, 2196},
    {1699,    6}, { 101, 3287}, {2368,  170}, { 623,  945},
    {3199,  881}, {3055, 2582}, { 849, 1745}, {1019, 1261},
    {1743, 2803}, {1298, 1245}, {2470, 2752}, { 472, 1536},
    {1841, 1421}, {1607,   70}, { 403, 3387}, { 671,  831},
    { 105,  654}, { 244,  767}, { 981, 1315}, {1153, 1921},
    {2681,  658}, {2774, 3251}, {2397,   75}, {1323, 1087},
    {2443, 1467}, { 542, 3376}, {   9,   81}, {3309, 1162},
    {3202, 2799}, { 889, 2125}, {3050, 3170}, { 163, 2370}
};

static const int16_t pqc_selene3_intt_lo_r3[64][2] = {
    {2201, 3432}, {1291, 1221}, {  85,  933}, {2686, 2968},
    {1098,  790}, {1288, 2209}, { 744, 1248}, {2384,  444},
    {2658,   25}, {3099,  765}, {2124, 3430}, { 338,  489},
    {2144,  235}, {2112, 3042}, {3422,  218}, {2351, 1831},
    { 768, 2945}, {3130, 2743}, {3354,  714}, {2272, 2049},
    { 329, 3222}, {2791, 3180}, {1769, 2328}, {1691, 1626},
    {3325,  417}, {2811,  514}, {  86, 1446}, {3409, 3455},
    {1965, 2725}, {3174, 1734}, {3315, 1723}, {1924, 1444},
    {3340, 3040}, {1834, 3142}, {2271, 2248}, { 586,    2},
    {3308,  920}, { 266, 1391}, { 778,  927}, {2460, 2093},
    { 411, 2041}, {1540,  294}, {2092, 3163}, {1648, 3020},
    {1675, 2537}, {1075, 2961}, { 285, 1685}, {2809, 1364},
    { 861, 1112}, { 618, 1505}, {2651, 2617}, {1156, 2345},
    { 811, 2673}, {2148, 3341}, { 622, 2557}, { 326,  784},
    { 804, 3328}, { 288, 3385}, {2343, 3256}, {2284,  129},
    { 143, 2578}, { 464, 2886}, { 894, 2007}, { 991,  879}
};

static const int16_t pqc_selene3_intt_hi_r3[64][2] = {
    {1108, 1287}, {2175,  890}, {1059,  782}, {1660, 1113},
    {2048, 2889}, {2585, 2989}, {2030,  468}, { 297, 1895},
    {3182, 2170}, {1681,  719}, { 108,  422}, {3357, 2344},
    {1984, 3113}, {1748, 2005}, { 174,  946}, {1350, 1983},
    {2207, 3265}, {3206, 2325}, {1401, 1132}, {2928, 2929},
    {1130,  344}, {1138, 2921}, {1379,  873}, {1668, 1474},
    { 755, 2317}, {3014, 1057}, {3227, 3135}, {3103, 2592},
    {1096, 1454}, {1802, 3243}, {3274,  214}, {2090, 2270},
    {2162, 1140}, { 562,  314}, { 760,  843}, {1729,  865},
    {1926,  345}, {2826, 1818}, {3145, 1644}, {2586, 1217},
    {2599, 2926}, {2715, 2703}, {3329,  754}, {1783, 2861},
    {1550, 3112}, { 582, 3271}, {2534, 1064}, {2135, 2240},
    {1679, 1301}, {1169, 3138}, {1552,  982}, {2981, 2156},
    {2513, 1147}, { 539,  399}, { 964, 1546}, {2306, 2310},
    { 279, 1904}, {2525, 2751}, {  52, 1198}, { 483, 1553},
    {2178, 2040}, { 419, 1219}, { 852, 3259}, { 202, 1417}
};

static const int16_t pqc_selene3_intt_lo_r2[15] = {
    1022, 1063, 1188, 1053, 3430, 1626, 3040, 2066, 940, 1776, 1458, 2078, 673, 2875, 124
};

static const int16_t pqc_selene3_intt_hi_r2[15] = {
    3183, 3057, 1914, 3425, 1685, 315, 2209, 1408, 1501, 1409, 2056, 251, 1531, 1907, 230
};

static const pqc_selene3_m24_row_t pqc_selene3_m24_hnf_mod4[19] = {
    { 0U, 2U, {1U, 0U, 0U, 1U, 0U, 1U, 1U, 0U, 0U, 1U, 1U, 0U, 1U, 0U, 0U, 1U, 1U, 0U, 0U, 1U, 0U, 3U, 1U, 2U}},
    { 1U, 2U, {0U, 1U, 0U, 1U, 0U, 1U, 0U, 1U, 0U, 1U, 0U, 1U, 0U, 1U, 0U, 1U, 1U, 0U, 1U, 0U, 1U, 0U, 3U, 2U}},
    { 2U, 2U, {0U, 0U, 1U, 1U, 0U, 0U, 1U, 1U, 0U, 0U, 1U, 1U, 0U, 0U, 1U, 1U, 1U, 1U, 0U, 0U, 1U, 3U, 2U, 0U}},
    { 3U, 1U, {0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 3U}},
    { 4U, 2U, {0U, 0U, 0U, 0U, 1U, 1U, 1U, 1U, 0U, 0U, 0U, 0U, 1U, 1U, 1U, 1U, 0U, 0U, 0U, 2U, 1U, 3U, 3U, 3U}},
    { 5U, 1U, {0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 1U, 1U, 1U, 3U, 1U, 3U, 1U, 3U}},
    { 6U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 1U, 1U, 1U, 3U, 1U, 1U, 3U, 3U}},
    { 7U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 1U, 1U, 1U, 3U, 1U, 1U, 1U, 1U}},
    { 8U, 2U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U, 1U}},
    { 9U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 2U, 0U, 2U, 0U, 0U}},
    {10U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 2U, 0U, 0U, 2U, 0U}},
    {11U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 2U, 0U, 0U, 0U, 2U}},
    {12U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 2U, 2U, 0U}},
    {13U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 2U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 2U}},
    {14U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 2U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 2U}},
    {16U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 0U, 2U, 0U, 2U, 2U, 0U}},
    {17U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 0U, 2U, 0U, 2U, 0U, 2U}},
    {18U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 2U, 0U, 0U, 2U, 2U}},
    {20U, 1U, {0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 0U, 2U, 2U, 2U, 2U}}
};

static const uint8_t pqc_selene3_h6_codewords[64][6] = {
    {0U, 0U, 0U, 0U, 0U, 0U}, {0U, 0U, 1U, 1U, 1U, 1U}, {0U, 0U, 2U, 2U, 2U, 2U}, {0U, 0U, 3U, 3U, 3U, 3U},
    {0U, 1U, 0U, 1U, 3U, 2U}, {0U, 1U, 1U, 0U, 2U, 3U}, {0U, 1U, 2U, 3U, 1U, 0U}, {0U, 1U, 3U, 2U, 0U, 1U},
    {0U, 2U, 0U, 2U, 1U, 3U}, {0U, 2U, 1U, 3U, 0U, 2U}, {0U, 2U, 2U, 0U, 3U, 1U}, {0U, 2U, 3U, 1U, 2U, 0U},
    {0U, 3U, 0U, 3U, 2U, 1U}, {0U, 3U, 1U, 2U, 3U, 0U}, {0U, 3U, 2U, 1U, 0U, 3U}, {0U, 3U, 3U, 0U, 1U, 2U},
    {1U, 0U, 0U, 1U, 2U, 3U}, {1U, 0U, 1U, 0U, 3U, 2U}, {1U, 0U, 2U, 3U, 0U, 1U}, {1U, 0U, 3U, 2U, 1U, 0U},
    {1U, 1U, 0U, 0U, 1U, 1U}, {1U, 1U, 1U, 1U, 0U, 0U}, {1U, 1U, 2U, 2U, 3U, 3U}, {1U, 1U, 3U, 3U, 2U, 2U},
    {1U, 2U, 0U, 3U, 3U, 0U}, {1U, 2U, 1U, 2U, 2U, 1U}, {1U, 2U, 2U, 1U, 1U, 2U}, {1U, 2U, 3U, 0U, 0U, 3U},
    {1U, 3U, 0U, 2U, 0U, 2U}, {1U, 3U, 1U, 3U, 1U, 3U}, {1U, 3U, 2U, 0U, 2U, 0U}, {1U, 3U, 3U, 1U, 3U, 1U},
    {2U, 0U, 0U, 2U, 3U, 1U}, {2U, 0U, 1U, 3U, 2U, 0U}, {2U, 0U, 2U, 0U, 1U, 3U}, {2U, 0U, 3U, 1U, 0U, 2U},
    {2U, 1U, 0U, 3U, 0U, 3U}, {2U, 1U, 1U, 2U, 1U, 2U}, {2U, 1U, 2U, 1U, 2U, 1U}, {2U, 1U, 3U, 0U, 3U, 0U},
    {2U, 2U, 0U, 0U, 2U, 2U}, {2U, 2U, 1U, 1U, 3U, 3U}, {2U, 2U, 2U, 2U, 0U, 0U}, {2U, 2U, 3U, 3U, 1U, 1U},
    {2U, 3U, 0U, 1U, 1U, 0U}, {2U, 3U, 1U, 0U, 0U, 1U}, {2U, 3U, 2U, 3U, 3U, 2U}, {2U, 3U, 3U, 2U, 2U, 3U},
    {3U, 0U, 0U, 3U, 1U, 2U}, {3U, 0U, 1U, 2U, 0U, 3U}, {3U, 0U, 2U, 1U, 3U, 0U}, {3U, 0U, 3U, 0U, 2U, 1U},
    {3U, 1U, 0U, 2U, 2U, 0U}, {3U, 1U, 1U, 3U, 3U, 1U}, {3U, 1U, 2U, 0U, 0U, 2U}, {3U, 1U, 3U, 1U, 1U, 3U},
    {3U, 2U, 0U, 1U, 0U, 1U}, {3U, 2U, 1U, 0U, 1U, 0U}, {3U, 2U, 2U, 3U, 2U, 3U}, {3U, 2U, 3U, 2U, 3U, 2U},
    {3U, 3U, 0U, 0U, 3U, 3U}, {3U, 3U, 1U, 1U, 2U, 2U}, {3U, 3U, 2U, 2U, 1U, 1U}, {3U, 3U, 3U, 3U, 0U, 0U}
};

static const uint8_t pqc_selene3_mog_cols[4][2][2] = {
    {{ 0U, 15U}, {14U,  1U}},
    {{12U,  3U}, { 2U, 13U}},
    {{10U,  5U}, { 4U, 11U}},
    {{ 6U,  9U}, { 8U,  7U}}
};

static const uint8_t pqc_selene3_dom_g[11]   = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'G'};
static const uint8_t pqc_selene3_dom_mat[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'M', 'A', 'T'};
static const uint8_t pqc_selene3_dom_cbd[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'C', 'B', 'D'};
static const uint8_t pqc_selene3_dom_pk[12]  = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'P', 'K'};
static const uint8_t pqc_selene3_dom_h[11]   = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'H'};
static const uint8_t pqc_selene3_dom_kdf[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'K', 'D', 'F'};
static const uint8_t pqc_selene3_dom_rej[13] = {'S', 'E', 'L', 'E', 'N', 'E', '-', 'v', '1', '-', 'R', 'E', 'J'};

static void pqc_selene3_wipe(void *ptr, size_t len) {
    if (ptr == NULL || len == 0U) {
        return;
    }
#if defined(__GNUC__) || defined(__clang__)
    memset(ptr, 0, len);
    __asm__ __volatile__("" : : "r"(ptr) : "memory");
#else
    {
        volatile uint8_t *vp = (volatile uint8_t *)ptr;
        size_t i;
        for (i = 0U; i < len; i++) {
            vp[i] = 0U;
        }
    }
#endif
}

static inline uint32_t pqc_selene3_ct_barrier_u32(uint32_t x) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(x));
    return x;
#else
    volatile uint32_t vx = x;
    return vx;
#endif
}

static inline uint64_t pqc_selene3_ct_barrier_u64(uint64_t x) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(x));
    return x;
#else
    volatile uint64_t vx = x;
    return vx;
#endif
}

static inline uint32_t pqc_selene3_sra31_u32(int32_t x) {
    uint32_t sign = (uint32_t)x >> 31U;
    return pqc_selene3_ct_barrier_u32(0U - sign);
}

static inline int32_t pqc_selene3_asr32(int32_t x, unsigned int s) {
    uint32_t ux = (uint32_t)x;
    uint32_t sign = ux >> 31U;
    uint32_t fill = (0U - sign) << (32U - s);
    return (int32_t)((ux >> s) | fill);
}

static inline uint64_t pqc_selene3_ct_lt64(uint64_t a, uint64_t b) {
    uint64_t diff = a - b;
    uint64_t borrow = ((~a & b) | ((~(a ^ b)) & diff)) >> 63U;
    return pqc_selene3_ct_barrier_u64(borrow);
}

static inline uint64_t pqc_selene3_ct_mask_u64(uint32_t bit) {
    return pqc_selene3_ct_barrier_u64(0ULL - (uint64_t)(bit & 1U));
}

static inline uint32_t pqc_selene3_ct_eq(const uint8_t *a, const uint8_t *b, size_t len) {
    uint32_t acc = 0U;
    size_t i;
    for (i = 0U; i < len; i++) {
        acc |= (uint32_t)(a[i] ^ b[i]);
    }
    return 1U ^ ((acc | pqc_selene3_ct_barrier_u32(0U - acc)) >> 31U);
}

static inline uint64_t pqc_selene3_rotl64(uint64_t x, unsigned int s) {
    return (x << (s & 63U)) | (x >> ((64U - s) & 63U));
}

static inline uint64_t pqc_selene3_load_le64(const uint8_t src[8]) {
    return ((uint64_t)src[0]) |
           ((uint64_t)src[1] << 8U) |
           ((uint64_t)src[2] << 16U) |
           ((uint64_t)src[3] << 24U) |
           ((uint64_t)src[4] << 32U) |
           ((uint64_t)src[5] << 40U) |
           ((uint64_t)src[6] << 48U) |
           ((uint64_t)src[7] << 56U);
}

static inline void pqc_selene3_store_le64(uint8_t dst[8], uint64_t v) {
    dst[0] = (uint8_t)(v & 0xFFULL);
    dst[1] = (uint8_t)((v >> 8U) & 0xFFULL);
    dst[2] = (uint8_t)((v >> 16U) & 0xFFULL);
    dst[3] = (uint8_t)((v >> 24U) & 0xFFULL);
    dst[4] = (uint8_t)((v >> 32U) & 0xFFULL);
    dst[5] = (uint8_t)((v >> 40U) & 0xFFULL);
    dst[6] = (uint8_t)((v >> 48U) & 0xFFULL);
    dst[7] = (uint8_t)((v >> 56U) & 0xFFULL);
}

static inline uint32_t pqc_selene3_load_le24(const uint8_t src[3]) {
    return ((uint32_t)src[0]) |
           ((uint32_t)src[1] << 8U) |
           ((uint32_t)src[2] << 16U);
}

static inline void pqc_selene3_store_le24(uint8_t dst[3], uint32_t v) {
    dst[0] = (uint8_t)(v & 0xFFU);
    dst[1] = (uint8_t)((v >> 8U) & 0xFFU);
    dst[2] = (uint8_t)((v >> 16U) & 0xFFU);
}

typedef struct {
    uint64_t st[25];
    uint8_t buf[PQC_SELENE3_SHAKE256_RATE];
    size_t pos;
    int squeezing;
} pqc_selene3_shake256_ctx;

static void pqc_selene3_keccak_f1600(uint64_t state[25]) {
    static const uint8_t pi_lane[24] = {
        10U,  7U, 11U, 17U, 18U,  3U,  5U, 16U,
         8U, 21U, 24U,  4U, 15U, 23U, 19U, 13U,
        12U,  2U, 20U, 14U, 22U,  9U,  6U,  1U
    };
    static const uint8_t rho_rot[24] = {
         1U,  3U,  6U, 10U, 15U, 21U, 28U, 36U,
        45U, 55U,  2U, 14U, 27U, 41U, 56U,  8U,
        25U, 43U, 62U, 18U, 39U, 61U, 20U, 44U
    };
    static const uint8_t mod5[10] = {0U, 1U, 2U, 3U, 4U, 0U, 1U, 2U, 3U, 4U};
    uint64_t bc[5];
    uint64_t t;
    size_t rnd, i, j;

    for (rnd = 0U; rnd < 24U; rnd++) {
        for (i = 0U; i < 5U; i++) {
            bc[i] = state[i] ^ state[i + 5U] ^ state[i + 10U] ^ state[i + 15U] ^ state[i + 20U];
        }
        for (i = 0U; i < 5U; i++) {
            t = bc[mod5[i + 4U]] ^ pqc_selene3_rotl64(bc[mod5[i + 1U]], 1U);
            for (j = 0U; j < 25U; j += 5U) {
                state[j + i] ^= t;
            }
        }
        t = state[1U];
        for (i = 0U; i < 24U; i++) {
            size_t dst = (size_t)pi_lane[i];
            uint64_t next = state[dst];
            state[dst] = pqc_selene3_rotl64(t, (unsigned int)rho_rot[i]);
            t = next;
        }
        for (j = 0U; j < 25U; j += 5U) {
            for (i = 0U; i < 5U; i++) {
                bc[i] = state[j + i];
            }
            for (i = 0U; i < 5U; i++) {
                state[j + i] ^= (~bc[mod5[i + 1U]]) & bc[mod5[i + 2U]];
            }
        }
        state[0U] ^= pqc_selene3_keccak_rc[rnd];
    }
    pqc_selene3_wipe(bc, sizeof(bc));
    t = 0ULL;
    (void)t;
}

static void pqc_selene3_shake256_init(pqc_selene3_shake256_ctx *ctx) {
    memset(ctx, 0, sizeof(*ctx));
}

static void pqc_selene3_shake256_absorb(pqc_selene3_shake256_ctx *ctx, const uint8_t *in, size_t in_len) {
    size_t off = 0U;
    size_t w;
    if (in == NULL || in_len == 0U || ctx->squeezing != 0) {
        return;
    }
    if (ctx->pos > 0U && ctx->pos < PQC_SELENE3_SHAKE256_RATE) {
        size_t take = PQC_SELENE3_SHAKE256_RATE - ctx->pos;
        if (take > in_len) {
            take = in_len;
        }
        memcpy(&ctx->buf[ctx->pos], in, take);
        ctx->pos += take;
        off += take;
        if (ctx->pos == PQC_SELENE3_SHAKE256_RATE) {
            for (w = 0U; w < 17U; w++) {
                ctx->st[w] ^= pqc_selene3_load_le64(&ctx->buf[w * 8U]);
            }
            pqc_selene3_keccak_f1600(ctx->st);
            pqc_selene3_wipe(ctx->buf, sizeof(ctx->buf));
            ctx->pos = 0U;
        }
    }
    while (off + PQC_SELENE3_SHAKE256_RATE <= in_len) {
        for (w = 0U; w < 17U; w++) {
            ctx->st[w] ^= pqc_selene3_load_le64(&in[off + w * 8U]);
        }
        pqc_selene3_keccak_f1600(ctx->st);
        off += PQC_SELENE3_SHAKE256_RATE;
    }
    if (off < in_len) {
        size_t rem = in_len - off;
        memcpy(ctx->buf, &in[off], rem);
        ctx->pos = rem;
    }
}

static void pqc_selene3_shake256_finalize(pqc_selene3_shake256_ctx *ctx) {
    size_t w;
    if (ctx->squeezing != 0 || ctx->pos >= PQC_SELENE3_SHAKE256_RATE) {
        return;
    }
    memset(&ctx->buf[ctx->pos], 0, PQC_SELENE3_SHAKE256_RATE - ctx->pos);
    ctx->buf[ctx->pos] ^= 0x1FU;
    ctx->buf[PQC_SELENE3_SHAKE256_RATE - 1U] ^= 0x80U;
    for (w = 0U; w < 17U; w++) {
        ctx->st[w] ^= pqc_selene3_load_le64(&ctx->buf[w * 8U]);
    }
    pqc_selene3_keccak_f1600(ctx->st);
    for (w = 0U; w < 17U; w++) {
        pqc_selene3_store_le64(&ctx->buf[w * 8U], ctx->st[w]);
    }
    ctx->pos = 0U;
    ctx->squeezing = 1;
}

static void pqc_selene3_shake256_squeeze(pqc_selene3_shake256_ctx *ctx, uint8_t *out, size_t out_len) {
    size_t off = 0U;
    size_t w;
    if (ctx->squeezing == 0) {
        pqc_selene3_shake256_finalize(ctx);
    }
    if (out == NULL || out_len == 0U) {
        return;
    }
    while (off < out_len) {
        if (ctx->pos < PQC_SELENE3_SHAKE256_RATE) {
            size_t avail = PQC_SELENE3_SHAKE256_RATE - ctx->pos;
            size_t rem = out_len - off;
            size_t take = (avail < rem) ? avail : rem;
            memcpy(&out[off], &ctx->buf[ctx->pos], take);
            pqc_selene3_wipe(&ctx->buf[ctx->pos], take);
            ctx->pos += take;
            off += take;
            continue;
        }
        if (out_len - off >= PQC_SELENE3_SHAKE256_RATE) {
            pqc_selene3_keccak_f1600(ctx->st);
            for (w = 0U; w < 17U; w++) {
                pqc_selene3_store_le64(&out[off + w * 8U], ctx->st[w]);
            }
            off += PQC_SELENE3_SHAKE256_RATE;
            ctx->pos = PQC_SELENE3_SHAKE256_RATE;
            continue;
        }
        pqc_selene3_keccak_f1600(ctx->st);
        for (w = 0U; w < 17U; w++) {
            pqc_selene3_store_le64(&ctx->buf[w * 8U], ctx->st[w]);
        }
        ctx->pos = 0U;
    }
}

static inline int16_t pqc_selene3_add_mod_q(int16_t a, int16_t b) {
    int32_t s = (int32_t)a + (int32_t)b - PQC_SELENE3_Q;
    uint32_t mask = pqc_selene3_sra31_u32(s);
    return (int16_t)(s + (int32_t)((uint32_t)PQC_SELENE3_Q & mask));
}

static inline int16_t pqc_selene3_sub_mod_q(int16_t a, int16_t b) {
    int32_t d = (int32_t)a - (int32_t)b;
    uint32_t mask = pqc_selene3_sra31_u32(d);
    return (int16_t)(d + (int32_t)((uint32_t)PQC_SELENE3_Q & mask));
}

static inline int16_t pqc_selene3_half_mod_q(int16_t a) {
    uint32_t v = (uint32_t)(uint16_t)a;
    uint32_t odd_mask = 0U - (v & 1U);
    return (int16_t)((v + ((uint32_t)PQC_SELENE3_Q & odd_mask)) >> 1U);
}

static inline int16_t pqc_selene3_barrett_reduce_q(int32_t x) {
    int32_t q_est = (int32_t)(((uint64_t)(uint32_t)x * PQC_SELENE3_BARRETT_MULT26) >> PQC_SELENE3_BARRETT_SHIFT26);
    int32_t r = x - q_est * PQC_SELENE3_Q - PQC_SELENE3_Q;
    uint32_t mask = pqc_selene3_sra31_u32(r);
    return (int16_t)(r + (int32_t)((uint32_t)PQC_SELENE3_Q & mask));
}

static inline int16_t pqc_selene3_mul_mod_q(int16_t a, int16_t b) {
    return pqc_selene3_barrett_reduce_q((int32_t)a * (int32_t)b);
}

static inline uint16_t pqc_selene3_compress_d(int16_t x, unsigned int d) {
    uint64_t num = ((uint64_t)(uint16_t)x << d) + ((uint64_t)PQC_SELENE3_Q >> 1U);
    uint64_t q_est = (num * PQC_SELENE3_SPLITRANK_MULT36) >> PQC_SELENE3_SPLITRANK_SHIFT36;
    uint64_t prod = q_est * (uint64_t)PQC_SELENE3_Q;
    uint64_t borrow = (num - prod) >> 63U;
    q_est -= borrow;
    return (uint16_t)(q_est & ((1ULL << d) - 1ULL));
}

static inline int16_t pqc_selene3_decompress_d(uint16_t c, unsigned int d) {
    return (int16_t)(((uint32_t)c * (uint32_t)PQC_SELENE3_Q + (1U << (d - 1U))) >> d);
}

static void pqc_selene3_ntt_half(int16_t *a, const int16_t r2[15], const int16_t r3[64][2]) {
    size_t idx2 = 0U;
    size_t idx3 = 0U;
    size_t layer, blk, j;
    for (layer = 0U; layer < 4U; layer++) {
        size_t n_blocks = (size_t)1U << (unsigned int)layer;
        size_t half = (size_t)72U >> (unsigned int)layer;
        size_t step = half << 1U;
        for (blk = 0U; blk < n_blocks; blk++) {
            size_t base = blk * step;
            int16_t w = r2[idx2++];
            for (j = 0U; j < half; j++) {
                int16_t u = a[base + j];
                int16_t v = pqc_selene3_mul_mod_q(a[base + j + half], w);
                a[base + j] = pqc_selene3_add_mod_q(u, v);
                a[base + j + half] = pqc_selene3_sub_mod_q(u, v);
            }
        }
    }
    for (layer = 0U; layer < 2U; layer++) {
        size_t n_blocks3 = (layer == 0U) ? 16U : 48U;
        size_t third = (layer == 0U) ? 3U : 1U;
        size_t step3 = (layer == 0U) ? 9U : 3U;
        for (blk = 0U; blk < n_blocks3; blk++) {
            size_t base = blk * step3;
            int16_t r0 = r3[idx3][0];
            int16_t r0_sq = r3[idx3][1];
            idx3++;
            for (j = 0U; j < third; j++) {
                int16_t u0 = a[base + j];
                int16_t u1 = pqc_selene3_mul_mod_q(a[base + j + third], r0);
                int16_t u2 = pqc_selene3_mul_mod_q(a[base + j + 2U * third], r0_sq);
                int16_t d = pqc_selene3_mul_mod_q(pqc_selene3_sub_mod_q(u1, u2), PQC_SELENE3_NTT_OMEGA3);
                a[base + j] = pqc_selene3_add_mod_q(pqc_selene3_add_mod_q(u0, u1), u2);
                a[base + j + third] = pqc_selene3_add_mod_q(pqc_selene3_sub_mod_q(u0, u2), d);
                a[base + j + 2U * third] = pqc_selene3_sub_mod_q(pqc_selene3_sub_mod_q(u0, u1), d);
            }
        }
    }
}

static void pqc_selene3_intt_half(int16_t *a, const int16_t r3[64][2], const int16_t r2[15]) {
    size_t idx3 = 0U;
    size_t idx2 = 0U;
    size_t layer, blk, j;
    for (layer = 0U; layer < 2U; layer++) {
        size_t n_blocks3 = (layer == 0U) ? 48U : 16U;
        size_t third = (layer == 0U) ? 1U : 3U;
        size_t step3 = (layer == 0U) ? 3U : 9U;
        for (blk = 0U; blk < n_blocks3; blk++) {
            size_t base = blk * step3;
            int16_t ir1 = r3[idx3][0];
            int16_t ir2 = r3[idx3][1];
            idx3++;
            for (j = 0U; j < third; j++) {
                int16_t y0 = a[base + j];
                int16_t y1 = a[base + j + third];
                int16_t y2 = a[base + j + 2U * third];
                int16_t d = pqc_selene3_mul_mod_q(pqc_selene3_sub_mod_q(y2, y1), PQC_SELENE3_NTT_OMEGA3);
                a[base + j] = pqc_selene3_mul_mod_q(pqc_selene3_add_mod_q(pqc_selene3_add_mod_q(y0, y1), y2), PQC_SELENE3_NTT_INV3);
                a[base + j + third] = pqc_selene3_mul_mod_q(pqc_selene3_add_mod_q(pqc_selene3_sub_mod_q(y0, y1), d), ir1);
                a[base + j + 2U * third] = pqc_selene3_mul_mod_q(pqc_selene3_sub_mod_q(pqc_selene3_sub_mod_q(y0, y2), d), ir2);
            }
        }
    }
    for (layer = 0U; layer < 4U; layer++) {
        size_t n_blocks = (size_t)8U >> (unsigned int)layer;
        size_t half = (size_t)9U << (unsigned int)layer;
        size_t step = half << 1U;
        for (blk = 0U; blk < n_blocks; blk++) {
            size_t base = blk * step;
            int16_t iw = r2[idx2++];
            for (j = 0U; j < half; j++) {
                int16_t y0 = a[base + j];
                int16_t y1 = a[base + j + half];
                a[base + j] = pqc_selene3_half_mod_q(pqc_selene3_add_mod_q(y0, y1));
                a[base + j + half] = pqc_selene3_mul_mod_q(pqc_selene3_sub_mod_q(y0, y1), iw);
            }
        }
    }
}

static void pqc_selene3_ntt288(int16_t dst[288], const int16_t src[288]) {
    size_t j;
    for (j = 0U; j < PQC_SELENE3_HALF_N; j++) {
        int16_t fj = src[j];
        int16_t fjh = src[j + PQC_SELENE3_HALF_N];
        int16_t t0 = pqc_selene3_mul_mod_q(fjh, PQC_SELENE3_NTT_OMEGA6);
        dst[j] = pqc_selene3_add_mod_q(fj, t0);
        dst[j + PQC_SELENE3_HALF_N] = pqc_selene3_sub_mod_q(pqc_selene3_add_mod_q(fj, fjh), t0);
    }
    pqc_selene3_ntt_half(&dst[0], pqc_selene3_ntt_lo_r2, pqc_selene3_ntt_lo_r3);
    pqc_selene3_ntt_half(&dst[PQC_SELENE3_HALF_N], pqc_selene3_ntt_hi_r2, pqc_selene3_ntt_hi_r3);
}

static void pqc_selene3_intt288(int16_t dst[288], const int16_t src[288]) {
    size_t j;
    if (dst != src) {
        memcpy(dst, src, PQC_SELENE3_N * sizeof(int16_t));
    }
    pqc_selene3_intt_half(&dst[0], pqc_selene3_intt_lo_r3, pqc_selene3_intt_lo_r2);
    pqc_selene3_intt_half(&dst[PQC_SELENE3_HALF_N], pqc_selene3_intt_hi_r3, pqc_selene3_intt_hi_r2);
    for (j = 0U; j < PQC_SELENE3_HALF_N; j++) {
        int16_t lo = dst[j];
        int16_t hi = dst[j + PQC_SELENE3_HALF_N];
        int16_t f1 = pqc_selene3_mul_mod_q(pqc_selene3_sub_mod_q(lo, hi), PQC_SELENE3_NTT_INV_DIFF_OMEGA6);
        int16_t f0 = pqc_selene3_sub_mod_q(lo, pqc_selene3_mul_mod_q(f1, PQC_SELENE3_NTT_OMEGA6));
        dst[j] = f0;
        dst[j + PQC_SELENE3_HALF_N] = f1;
    }
}

static void pqc_selene3_poly_mul_acc(int16_t acc[288], const int16_t a[288], const int16_t b[288]) {
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i++) {
        acc[i] = pqc_selene3_add_mod_q(acc[i], pqc_selene3_mul_mod_q(a[i], b[i]));
    }
}

static void pqc_selene3_poly_add(int16_t dst[288], const int16_t b[288]) {
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i++) {
        dst[i] = pqc_selene3_add_mod_q(dst[i], b[i]);
    }
}

static void pqc_selene3_cbd2(int16_t dst[288], const uint8_t buf[144]) {
    size_t idx;
    for (idx = 0U; idx < PQC_SELENE3_HALF_N; idx++) {
        uint32_t b = (uint32_t)buf[idx];
        int32_t a0 = (int32_t)((b & 1U) + ((b >> 1U) & 1U));
        int32_t b0 = (int32_t)(((b >> 2U) & 1U) + ((b >> 3U) & 1U));
        int32_t d0 = a0 - b0;
        int32_t a1 = (int32_t)(((b >> 4U) & 1U) + ((b >> 5U) & 1U));
        int32_t b1 = (int32_t)(((b >> 6U) & 1U) + ((b >> 7U) & 1U));
        int32_t d1 = a1 - b1;
        dst[2U * idx] = (int16_t)(d0 + (int32_t)((uint32_t)PQC_SELENE3_Q & pqc_selene3_sra31_u32(d0)));
        dst[2U * idx + 1U] = (int16_t)(d1 + (int32_t)((uint32_t)PQC_SELENE3_Q & pqc_selene3_sra31_u32(d1)));
    }
}

static void pqc_selene3_pack_poly12(uint8_t dst[432], const int16_t poly[288]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i += 2U) {
        uint32_t c0 = (uint32_t)(uint16_t)poly[i];
        uint32_t c1 = (uint32_t)(uint16_t)poly[i + 1U];
        dst[off] = (uint8_t)(c0 & 0xFFU);
        dst[off + 1U] = (uint8_t)(((c0 >> 8U) & 0x0FU) | ((c1 & 0x0FU) << 4U));
        dst[off + 2U] = (uint8_t)((c1 >> 4U) & 0xFFU);
        off += 3U;
    }
}

static uint32_t pqc_selene3_unpack_poly12_strict(int16_t dst[288], const uint8_t src[432]) {
    uint32_t bad = 0U;
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i += 2U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        uint16_t c0 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
        uint16_t c1 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
        bad |= pqc_selene3_sra31_u32((PQC_SELENE3_Q - 1) - (int32_t)c0);
        bad |= pqc_selene3_sra31_u32((PQC_SELENE3_Q - 1) - (int32_t)c1);
        dst[i] = (int16_t)c0;
        dst[i + 1U] = (int16_t)c1;
        off += 3U;
    }
    return bad;
}

static void pqc_selene3_pack_poly10(uint8_t dst[360], const uint16_t vals[288]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i += 4U) {
        uint32_t c0 = (uint32_t)vals[i] & 0x3FFU;
        uint32_t c1 = (uint32_t)vals[i + 1U] & 0x3FFU;
        uint32_t c2 = (uint32_t)vals[i + 2U] & 0x3FFU;
        uint32_t c3 = (uint32_t)vals[i + 3U] & 0x3FFU;
        dst[off] = (uint8_t)(c0 & 0xFFU);
        dst[off + 1U] = (uint8_t)((c0 >> 8U) | ((c1 & 0x3FU) << 2U));
        dst[off + 2U] = (uint8_t)((c1 >> 6U) | ((c2 & 0x0FU) << 4U));
        dst[off + 3U] = (uint8_t)((c2 >> 4U) | ((c3 & 0x03U) << 6U));
        dst[off + 4U] = (uint8_t)(c3 >> 2U);
        off += 5U;
    }
}

static void pqc_selene3_unpack_poly10(uint16_t dst[288], const uint8_t src[360]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_N; i += 4U) {
        uint32_t b0 = (uint32_t)src[off];
        uint32_t b1 = (uint32_t)src[off + 1U];
        uint32_t b2 = (uint32_t)src[off + 2U];
        uint32_t b3 = (uint32_t)src[off + 3U];
        uint32_t b4 = (uint32_t)src[off + 4U];
        dst[i] = (uint16_t)((b0 | (b1 << 8U)) & 0x3FFU);
        dst[i + 1U] = (uint16_t)(((b1 >> 2U) | (b2 << 6U)) & 0x3FFU);
        dst[i + 2U] = (uint16_t)(((b2 >> 4U) | (b3 << 4U)) & 0x3FFU);
        dst[i + 3U] = (uint16_t)(((b3 >> 6U) | (b4 << 2U)) & 0x3FFU);
        off += 5U;
    }
}

static void pqc_selene3_pack_v(uint8_t dst[165], const uint16_t vals[264]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_V_COEFFS; i += 8U) {
        uint64_t acc = ((uint64_t)(vals[i] & 0x1FU)) |
                       ((uint64_t)(vals[i + 1U] & 0x1FU) << 5U) |
                       ((uint64_t)(vals[i + 2U] & 0x1FU) << 10U) |
                       ((uint64_t)(vals[i + 3U] & 0x1FU) << 15U) |
                       ((uint64_t)(vals[i + 4U] & 0x1FU) << 20U) |
                       ((uint64_t)(vals[i + 5U] & 0x1FU) << 25U) |
                       ((uint64_t)(vals[i + 6U] & 0x1FU) << 30U) |
                       ((uint64_t)(vals[i + 7U] & 0x1FU) << 35U);
        dst[off] = (uint8_t)(acc & 0xFFULL);
        dst[off + 1U] = (uint8_t)((acc >> 8U) & 0xFFULL);
        dst[off + 2U] = (uint8_t)((acc >> 16U) & 0xFFULL);
        dst[off + 3U] = (uint8_t)((acc >> 24U) & 0xFFULL);
        dst[off + 4U] = (uint8_t)((acc >> 32U) & 0xFFULL);
        off += 5U;
    }
}

static void pqc_selene3_unpack_v(uint16_t dst[264], const uint8_t src[165]) {
    size_t off = 0U;
    size_t i;
    for (i = 0U; i < PQC_SELENE3_V_COEFFS; i += 8U) {
        uint64_t acc = ((uint64_t)src[off]) |
                       ((uint64_t)src[off + 1U] << 8U) |
                       ((uint64_t)src[off + 2U] << 16U) |
                       ((uint64_t)src[off + 3U] << 24U) |
                       ((uint64_t)src[off + 4U] << 32U);
        dst[i] = (uint16_t)(acc & 0x1FU);
        dst[i + 1U] = (uint16_t)((acc >> 5U) & 0x1FU);
        dst[i + 2U] = (uint16_t)((acc >> 10U) & 0x1FU);
        dst[i + 3U] = (uint16_t)((acc >> 15U) & 0x1FU);
        dst[i + 4U] = (uint16_t)((acc >> 20U) & 0x1FU);
        dst[i + 5U] = (uint16_t)((acc >> 25U) & 0x1FU);
        dst[i + 6U] = (uint16_t)((acc >> 30U) & 0x1FU);
        dst[i + 7U] = (uint16_t)((acc >> 35U) & 0x1FU);
        off += 5U;
    }
}

static inline int32_t pqc_selene3_ct_select_i32(int32_t v0, int32_t v1, int32_t sel) {
    uint32_t mask = pqc_selene3_ct_barrier_u32(0U - ((uint32_t)sel & 1U));
    return (int32_t)(((uint32_t)v0 & ~mask) | ((uint32_t)v1 & mask));
}

static inline uint32_t pqc_selene3_ct_lt_mask_u32(int32_t a, int32_t b) {
    return pqc_selene3_ct_barrier_u32(pqc_selene3_sra31_u32(a - b));
}

static inline int32_t pqc_selene3_clamp_inf_i32(int32_t x) {
    uint32_t mask = pqc_selene3_ct_lt_mask_u32(PQC_SELENE3_INF_I32, x);
    return (int32_t)(((uint32_t)x & ~mask) | ((uint32_t)PQC_SELENE3_INF_I32 & mask));
}

static inline int32_t pqc_selene3_ct_eq_mask_i32(int32_t a, int32_t b) {
    uint32_t diff = (uint32_t)a ^ (uint32_t)b;
    uint32_t is_eq = 1U ^ ((diff | pqc_selene3_ct_barrier_u32(0U - diff)) >> 31U);
    return (int32_t)(0U - is_eq);
}

static void pqc_selene3_leech_encode_block(uint16_t out[24], uint32_t msg24) {
    uint32_t y[24];
    unsigned int shift = 0U;
    size_t r, j;
    memset(y, 0, sizeof(y));
    for (r = 0U; r < 19U; r++) {
        const pqc_selene3_m24_row_t *row = &pqc_selene3_m24_hnf_mod4[r];
        unsigned int nbits = (unsigned int)row->nbits;
        uint32_t mask = (1U << nbits) - 1U;
        uint32_t coeff = (msg24 >> shift) & mask;
        shift += nbits;
        for (j = (size_t)row->row_idx; j < 24U; j++) {
            y[j] = (y[j] + coeff * (uint32_t)row->entries[j]) & 3U;
        }
    }
    for (j = 0U; j < 24U; j++) {
        out[j] = (uint16_t)((y[j] * (uint32_t)PQC_SELENE3_Q + 2U) >> 2U);
    }
    pqc_selene3_wipe(y, sizeof(y));
}

static uint32_t pqc_selene3_leech_decode_block(const uint16_t w[24], int32_t cvp_work[512]) {
    int32_t *q0_m0 = &cvp_work[0];
    int32_t *q0_m1 = &cvp_work[24];
    int32_t *q1_m0 = &cvp_work[48];
    int32_t *q1_m1 = &cvp_work[72];
    int32_t *s0_m0 = &cvp_work[96];
    int32_t *s0_m1 = &cvp_work[120];
    int32_t *s1_m0 = &cvp_work[144];
    int32_t *s1_m1 = &cvp_work[168];
    int32_t *t_vec = &cvp_work[196];
    int32_t *d0    = &cvp_work[220];
    int32_t *d1    = &cvp_work[244];
    int32_t *del0  = &cvp_work[268];
    int32_t *del1  = &cvp_work[292];
    int32_t *col_cost = &cvp_work[316];
    int32_t *col_zpar = &cvp_work[412];
    int32_t col_mindel[6][16];
    int32_t col_minidx[6][16];
    int32_t best_x[24];
    int32_t y_vec[24];
    uint64_t best_key = ((uint64_t)(uint32_t)PQC_SELENE3_INF_I32 << 9U) | 999ULL;
    int32_t best_m = 0;
    int32_t best_cw = 0;
    int32_t best_flip = -1;
    uint32_t msg24 = 0U;
    unsigned int shift = 0U;
    size_t k, i, j, pat, r, h_idx, dst_st;
    int32_t m, p_col;

    for (k = 0U; k < 12U; k++) {
        int32_t a = (int32_t)w[2U * k];
        int32_t b = (int32_t)w[2U * k + 1U];
        t_vec[2U * k] = (int32_t)((uint32_t)(a + b) << 2U);
        t_vec[2U * k + 1U] = (int32_t)((uint32_t)(a - b) << 2U);
    }

    for (m = 0; m < 2; m++) {
        int32_t *q0 = (m == 0) ? q0_m0 : q0_m1;
        int32_t *q1 = (m == 0) ? q1_m0 : q1_m1;
        int32_t *s0 = (m == 0) ? s0_m0 : s0_m1;
        int32_t *s1 = (m == 0) ? s1_m0 : s1_m1;
        int32_t mq = m * PQC_SELENE3_Q;

        for (i = 0U; i < 24U; i++) {
            int32_t ti = t_vec[i] - mq;
            int32_t prod0 = (int32_t)((uint32_t)(ti + PQC_SELENE3_TWO_Q) * 38825U + 3564U);
            int32_t qi0 = pqc_selene3_asr32(prod0, 29U);
            int32_t diff0 = ti - (int32_t)((uint32_t)qi0 << 2U) * PQC_SELENE3_Q;
            int32_t di0 = (int32_t)((uint32_t)diff0 * (uint32_t)diff0);
            int32_t si0 = (int32_t)(1U | pqc_selene3_sra31_u32(diff0));
            int32_t diff0_flip = diff0 - si0 * PQC_SELENE3_FOUR_Q;

            int32_t num1 = ti - PQC_SELENE3_TWO_Q;
            int32_t prod1 = (int32_t)((uint32_t)(num1 + PQC_SELENE3_TWO_Q) * 38825U + 3564U);
            int32_t qi1 = pqc_selene3_asr32(prod1, 29U);
            int32_t diff1 = ti - (2 + (int32_t)((uint32_t)qi1 << 2U)) * PQC_SELENE3_Q;
            int32_t di1 = (int32_t)((uint32_t)diff1 * (uint32_t)diff1);
            int32_t si1 = (int32_t)(1U | pqc_selene3_sra31_u32(diff1));
            int32_t diff1_flip = diff1 - si1 * PQC_SELENE3_FOUR_Q;

            d0[i] = di0;
            del0[i] = (int32_t)((uint32_t)diff0_flip * (uint32_t)diff0_flip) - di0;
            q0[i] = qi0;
            s0[i] = si0;

            d1[i] = di1;
            del1[i] = (int32_t)((uint32_t)diff1_flip * (uint32_t)diff1_flip) - di1;
            q1[i] = qi1;
            s1[i] = si1;
        }

        for (j = 0U; j < 6U; j++) {
            size_t base = 4U * j;
            for (pat = 0U; pat < 16U; pat++) {
                int32_t c_sum = 0;
                int32_t zp = 0;
                int32_t md = PQC_SELENE3_INF_I32;
                int32_t mi = 0;
                for (r = 0U; r < 4U; r++) {
                    size_t idx = base + r;
                    int32_t bit = (int32_t)((pat >> (unsigned int)r) & 1U);
                    int32_t di = pqc_selene3_ct_select_i32(d0[idx], d1[idx], bit);
                    int32_t deli = pqc_selene3_ct_select_i32(del0[idx], del1[idx], bit);
                    int32_t qi = pqc_selene3_ct_select_i32(q0[idx], q1[idx], bit);
                    uint32_t take = pqc_selene3_ct_lt_mask_u32(deli, md);
                    c_sum += di;
                    zp = (int32_t)((uint32_t)zp ^ ((uint32_t)qi & 1U));
                    md = (int32_t)(((uint32_t)md & ~take) | ((uint32_t)deli & take));
                    mi = (int32_t)(((uint32_t)mi & ~take) | ((uint32_t)r & take));
                }
                col_cost[j * 16U + pat] = c_sum;
                col_zpar[j * 16U + pat] = zp;
                col_mindel[j][pat] = md;
                col_minidx[j][pat] = mi;
            }
        }

        for (p_col = 0; p_col < 2; p_col++) {
            for (h_idx = 0U; h_idx < 64U; h_idx++) {
                const uint8_t *h = pqc_selene3_h6_codewords[h_idx];
                int32_t dp0[4] = {0, PQC_SELENE3_INF_I32, PQC_SELENE3_INF_I32, PQC_SELENE3_INF_I32};
                int32_t dp1[4] = {PQC_SELENE3_INF_I32, PQC_SELENE3_INF_I32, PQC_SELENE3_INF_I32, PQC_SELENE3_INF_I32};
                int32_t cw0[4] = {0, 0, 0, 0};
                int32_t cw1[4] = {0, 0, 0, 0};
                int32_t fl1[4] = {-1, -1, -1, -1};

                for (j = 0U; j < 6U; j++) {
                    size_t pat0 = (size_t)pqc_selene3_mog_cols[h[j]][p_col][0];
                    size_t pat1 = (size_t)pqc_selene3_mog_cols[h[j]][p_col][1];
                    int32_t c_a = col_cost[j * 16U + pat0];
                    int32_t z_a = col_zpar[j * 16U + pat0];
                    int32_t md_a = col_mindel[j][pat0];
                    int32_t mi_a = (int32_t)(4U * j) + col_minidx[j][pat0];
                    int32_t c_b = col_cost[j * 16U + pat1];
                    int32_t z_b = col_zpar[j * 16U + pat1];
                    int32_t md_b = col_mindel[j][pat1];
                    int32_t mi_b = (int32_t)(4U * j) + col_minidx[j][pat1];
                    unsigned int sh = (unsigned int)(4U * j);
                    int32_t pat0_sh = (int32_t)((uint32_t)pat0 << sh);
                    int32_t pat1_sh = (int32_t)((uint32_t)pat1 << sh);
                    int32_t ndp0[4], ndp1[4], ncw0[4], ncw1[4], nfl1[4];

                    for (dst_st = 0U; dst_st < 4U; dst_st++) {
                        size_t tp = dst_st >> 1U;
                        int32_t zp = (int32_t)(dst_st & 1U);
                        size_t base_a = tp << 1U;
                        size_t base_b = (tp ^ 1U) << 1U;
                        int32_t sel_a = (int32_t)((uint32_t)zp ^ (uint32_t)z_a);
                        int32_t sel_b = (int32_t)((uint32_t)zp ^ (uint32_t)z_b);

                        int32_t dp0_a0 = pqc_selene3_ct_select_i32(dp0[base_a], dp0[base_a + 1U], sel_a);
                        int32_t dp0_af = pqc_selene3_ct_select_i32(dp0[base_a + 1U], dp0[base_a], sel_a);
                        int32_t cw0_a0 = pqc_selene3_ct_select_i32(cw0[base_a], cw0[base_a + 1U], sel_a);
                        int32_t cw0_af = pqc_selene3_ct_select_i32(cw0[base_a + 1U], cw0[base_a], sel_a);
                        int32_t dp1_a0 = pqc_selene3_ct_select_i32(dp1[base_a], dp1[base_a + 1U], sel_a);
                        int32_t cw1_a0 = pqc_selene3_ct_select_i32(cw1[base_a], cw1[base_a + 1U], sel_a);
                        int32_t fl1_a0 = pqc_selene3_ct_select_i32(fl1[base_a], fl1[base_a + 1U], sel_a);

                        int32_t dp0_b0 = pqc_selene3_ct_select_i32(dp0[base_b], dp0[base_b + 1U], sel_b);
                        int32_t dp0_bf = pqc_selene3_ct_select_i32(dp0[base_b + 1U], dp0[base_b], sel_b);
                        int32_t cw0_b0 = pqc_selene3_ct_select_i32(cw0[base_b], cw0[base_b + 1U], sel_b);
                        int32_t cw0_bf = pqc_selene3_ct_select_i32(cw0[base_b + 1U], cw0[base_b], sel_b);
                        int32_t dp1_b0 = pqc_selene3_ct_select_i32(dp1[base_b], dp1[base_b + 1U], sel_b);
                        int32_t cw1_b0 = pqc_selene3_ct_select_i32(cw1[base_b], cw1[base_b + 1U], sel_b);
                        int32_t fl1_b0 = pqc_selene3_ct_select_i32(fl1[base_b], fl1[base_b + 1U], sel_b);

                        int32_t va = pqc_selene3_clamp_inf_i32(dp0_a0 + c_a);
                        int32_t vb = pqc_selene3_clamp_inf_i32(dp0_b0 + c_b);
                        uint32_t take_b = pqc_selene3_ct_lt_mask_u32(vb, va);

                        int32_t best_u = pqc_selene3_clamp_inf_i32(dp1_a0 + c_a);
                        int32_t best_w = (int32_t)((uint32_t)cw1_a0 | (uint32_t)pat0_sh);
                        int32_t best_f = fl1_a0;

                        int32_t u1 = pqc_selene3_clamp_inf_i32(dp0_af + c_a + md_a);
                        int32_t w1 = (int32_t)((uint32_t)cw0_af | (uint32_t)pat0_sh);
                        uint32_t m1 = pqc_selene3_ct_lt_mask_u32(u1, best_u);

                        int32_t u2 = pqc_selene3_clamp_inf_i32(dp1_b0 + c_b);
                        int32_t w2 = (int32_t)((uint32_t)cw1_b0 | (uint32_t)pat1_sh);
                        uint32_t m2;

                        int32_t u3 = pqc_selene3_clamp_inf_i32(dp0_bf + c_b + md_b);
                        int32_t w3 = (int32_t)((uint32_t)cw0_bf | (uint32_t)pat1_sh);
                        uint32_t m3;

                        ndp0[dst_st] = (int32_t)(((uint32_t)va & ~take_b) | ((uint32_t)vb & take_b));
                        ncw0[dst_st] = (int32_t)((((uint32_t)cw0_a0 | (uint32_t)pat0_sh) & ~take_b) |
                                                 (((uint32_t)cw0_b0 | (uint32_t)pat1_sh) & take_b));

                        best_u = (int32_t)(((uint32_t)best_u & ~m1) | ((uint32_t)u1 & m1));
                        best_w = (int32_t)(((uint32_t)best_w & ~m1) | ((uint32_t)w1 & m1));
                        best_f = (int32_t)(((uint32_t)best_f & ~m1) | ((uint32_t)mi_a & m1));

                        m2 = pqc_selene3_ct_lt_mask_u32(u2, best_u);
                        best_u = (int32_t)(((uint32_t)best_u & ~m2) | ((uint32_t)u2 & m2));
                        best_w = (int32_t)(((uint32_t)best_w & ~m2) | ((uint32_t)w2 & m2));
                        best_f = (int32_t)(((uint32_t)best_f & ~m2) | ((uint32_t)fl1_b0 & m2));

                        m3 = pqc_selene3_ct_lt_mask_u32(u3, best_u);
                        best_u = (int32_t)(((uint32_t)best_u & ~m3) | ((uint32_t)u3 & m3));
                        best_w = (int32_t)(((uint32_t)best_w & ~m3) | ((uint32_t)w3 & m3));
                        best_f = (int32_t)(((uint32_t)best_f & ~m3) | ((uint32_t)mi_b & m3));

                        ndp1[dst_st] = best_u;
                        ncw1[dst_st] = best_w;
                        nfl1[dst_st] = best_f;
                    }

                    for (dst_st = 0U; dst_st < 4U; dst_st++) {
                        dp0[dst_st] = ndp0[dst_st];
                        dp1[dst_st] = ndp1[dst_st];
                        cw0[dst_st] = ncw0[dst_st];
                        cw1[dst_st] = ncw1[dst_st];
                        fl1[dst_st] = nfl1[dst_st];
                    }
                }

                {
                    size_t final_st = ((size_t)p_col << 1U) | (size_t)m;
                    uint64_t cid_base = (uint64_t)(((uint32_t)m << 8U) |
                                                   ((uint32_t)p_col << 7U) |
                                                   ((uint32_t)h_idx << 1U));
                    uint64_t key0 = ((uint64_t)(uint32_t)dp0[final_st] << 9U) | cid_base;
                    uint64_t mask0_u64 = pqc_selene3_ct_mask_u64((uint32_t)pqc_selene3_ct_lt64(key0, best_key));
                    uint32_t mask0 = (uint32_t)mask0_u64;
                    uint64_t key1;
                    uint64_t mask1_u64;
                    uint32_t mask1;

                    best_key = (best_key & ~mask0_u64) | (key0 & mask0_u64);
                    best_m = (int32_t)(((uint32_t)best_m & ~mask0) | ((uint32_t)m & mask0));
                    best_cw = (int32_t)(((uint32_t)best_cw & ~mask0) | ((uint32_t)cw0[final_st] & mask0));
                    best_flip = (int32_t)(((uint32_t)best_flip & ~mask0) | (0xFFFFFFFFU & mask0));

                    key1 = ((uint64_t)(uint32_t)dp1[final_st] << 9U) | (cid_base | 1ULL);
                    mask1_u64 = pqc_selene3_ct_mask_u64((uint32_t)pqc_selene3_ct_lt64(key1, best_key));
                    mask1 = (uint32_t)mask1_u64;

                    best_key = (best_key & ~mask1_u64) | (key1 & mask1_u64);
                    best_m = (int32_t)(((uint32_t)best_m & ~mask1) | ((uint32_t)m & mask1));
                    best_cw = (int32_t)(((uint32_t)best_cw & ~mask1) | ((uint32_t)cw1[final_st] & mask1));
                    best_flip = (int32_t)(((uint32_t)best_flip & ~mask1) | ((uint32_t)fl1[final_st] & mask1));
                }
            }
        }
    }

    for (i = 0U; i < 24U; i++) {
        int32_t bit = (int32_t)(((uint32_t)best_cw >> (unsigned int)i) & 1U);
        int32_t qm0 = pqc_selene3_ct_select_i32(q0_m0[i], q0_m1[i], best_m);
        int32_t qm1 = pqc_selene3_ct_select_i32(q1_m0[i], q1_m1[i], best_m);
        int32_t sm0 = pqc_selene3_ct_select_i32(s0_m0[i], s0_m1[i], best_m);
        int32_t sm1 = pqc_selene3_ct_select_i32(s1_m0[i], s1_m1[i], best_m);
        int32_t qi = pqc_selene3_ct_select_i32(qm0, qm1, bit);
        int32_t si = pqc_selene3_ct_select_i32(sm0, sm1, bit);
        qi += (int32_t)((uint32_t)si & (uint32_t)pqc_selene3_ct_eq_mask_i32((int32_t)i, best_flip));
        best_x[i] = best_m + (int32_t)((uint32_t)bit << 1U) + (int32_t)((uint32_t)qi << 2U);
    }

    for (k = 0U; k < 12U; k++) {
        int32_t a = best_x[2U * k];
        int32_t b = best_x[2U * k + 1U];
        y_vec[2U * k] = (int32_t)(((uint32_t)(a + b) >> 1U) & 3U);
        y_vec[2U * k + 1U] = (int32_t)(((uint32_t)(a - b) >> 1U) & 3U);
    }

    for (r = 0U; r < 19U; r++) {
        const pqc_selene3_m24_row_t *row = &pqc_selene3_m24_hnf_mod4[r];
        unsigned int nbits = (unsigned int)row->nbits;
        size_t r_idx = (size_t)row->row_idx;
        uint32_t coeff = ((uint32_t)y_vec[r_idx] >> (2U - nbits)) & ((1U << nbits) - 1U);
        msg24 |= (coeff << shift);
        shift += nbits;
        for (j = r_idx; j < 24U; j++) {
            y_vec[j] = (int32_t)(((uint32_t)y_vec[j] - coeff * (uint32_t)row->entries[j]) & 3U);
        }
    }

    pqc_selene3_wipe(cvp_work, 512U * sizeof(int32_t));
    pqc_selene3_wipe(col_mindel, sizeof(col_mindel));
    pqc_selene3_wipe(col_minidx, sizeof(col_minidx));
    pqc_selene3_wipe(best_x, sizeof(best_x));
    pqc_selene3_wipe(y_vec, sizeof(y_vec));
    return msg24;
}

static void pqc_selene3_sample_ntt(
    int16_t dst[288], const uint8_t rho[32], uint8_t row_r, uint8_t col_c, pqc_selene3_shake256_ctx *xof) {
    uint8_t hdr[3];
    uint8_t stream[138];
    uint8_t rem[2] = {0U, 0U};
    size_t rem_len = 0U;
    size_t cnt = 0U;
    hdr[0] = 3U;
    hdr[1] = row_r;
    hdr[2] = col_c;
    pqc_selene3_shake256_init(xof);
    pqc_selene3_shake256_absorb(xof, pqc_selene3_dom_mat, sizeof(pqc_selene3_dom_mat));
    pqc_selene3_shake256_absorb(xof, hdr, sizeof(hdr));
    pqc_selene3_shake256_absorb(xof, rho, 32U);
    pqc_selene3_shake256_finalize(xof);
    while (cnt < PQC_SELENE3_N) {
        size_t total = rem_len + PQC_SELENE3_SHAKE256_RATE;
        size_t pos = 0U;
        size_t r_idx;
        for (r_idx = 0U; r_idx < rem_len; r_idx++) {
            stream[r_idx] = rem[r_idx];
        }
        pqc_selene3_shake256_squeeze(xof, &stream[rem_len], PQC_SELENE3_SHAKE256_RATE);
        for (; pos + 3U <= total && cnt < PQC_SELENE3_N; pos += 3U) {
            uint32_t b0 = (uint32_t)stream[pos];
            uint32_t b1 = (uint32_t)stream[pos + 1U];
            uint32_t b2 = (uint32_t)stream[pos + 2U];
            uint16_t d1 = (uint16_t)(b0 | ((b1 & 0x0FU) << 8U));
            uint16_t d2 = (uint16_t)((b1 >> 4U) | (b2 << 4U));
            if (d1 < PQC_SELENE3_Q) {
                dst[cnt++] = (int16_t)d1;
            }
            if (d2 < PQC_SELENE3_Q && cnt < PQC_SELENE3_N) {
                dst[cnt++] = (int16_t)d2;
            }
        }
        if (cnt < PQC_SELENE3_N) {
            rem_len = total - pos;
            for (r_idx = 0U; r_idx < rem_len; r_idx++) {
                rem[r_idx] = stream[pos + r_idx];
            }
        } else {
            rem_len = 0U;
        }
    }
    pqc_selene3_wipe(xof, sizeof(*xof));
}

static void pqc_selene3_sample_cbd2(
    int16_t dst[288], const uint8_t seed[32], uint8_t nonce, pqc_selene3_shake256_ctx *xof) {
    uint8_t hdr[2];
    uint8_t buf[144];
    hdr[0] = 3U;
    hdr[1] = nonce;
    pqc_selene3_shake256_init(xof);
    pqc_selene3_shake256_absorb(xof, pqc_selene3_dom_cbd, sizeof(pqc_selene3_dom_cbd));
    pqc_selene3_shake256_absorb(xof, hdr, sizeof(hdr));
    pqc_selene3_shake256_absorb(xof, seed, 32U);
    pqc_selene3_shake256_squeeze(xof, buf, sizeof(buf));
    pqc_selene3_wipe(xof, sizeof(*xof));
    pqc_selene3_cbd2(dst, buf);
    pqc_selene3_wipe(buf, sizeof(buf));
}

static void pqc_selene3_pke_encrypt(
    uint8_t ct_out[1245],
    const int16_t *t_hat,
    const int16_t *a_t,
    const uint8_t msg33[33],
    const uint8_t pke_coins[32],
    pqc_selene3_shake256_ctx *xof) {
    int16_t r_hat[3][288];
    int16_t e1[3][288];
    int16_t e2[288];
    int16_t acc[288];
    int16_t tmp[288];
    uint16_t enc_blk[24];
    uint16_t v_comp[264];
    uint16_t u_comp[288];
    size_t i, j, blk;

    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(tmp, pke_coins, (uint8_t)i, xof);
        pqc_selene3_ntt288(r_hat[i], tmp);
    }
    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(e1[i], pke_coins, (uint8_t)(3U + i), xof);
    }
    pqc_selene3_sample_cbd2(e2, pke_coins, (uint8_t)(2U * 3U), xof);

    for (i = 0U; i < 3U; i++) {
        memset(acc, 0, sizeof(acc));
        for (j = 0U; j < 3U; j++) {
            pqc_selene3_poly_mul_acc(acc, &a_t[(i * 3U + j) * 288U], r_hat[j]);
        }
        pqc_selene3_intt288(tmp, acc);
        pqc_selene3_poly_add(tmp, e1[i]);
        for (j = 0U; j < PQC_SELENE3_N; j++) {
            u_comp[j] = pqc_selene3_compress_d(tmp[j], 10U);
        }
        pqc_selene3_pack_poly10(&ct_out[i * 360U], u_comp);
    }

    memset(acc, 0, sizeof(acc));
    for (j = 0U; j < 3U; j++) {
        pqc_selene3_poly_mul_acc(acc, &t_hat[j * 288U], r_hat[j]);
    }
    pqc_selene3_intt288(tmp, acc);
    pqc_selene3_poly_add(tmp, e2);

    for (blk = 0U; blk < PQC_SELENE3_LEECH_BLOCKS; blk++) {
        uint32_t m24 = pqc_selene3_load_le24(&msg33[3U * blk]);
        size_t base = 24U * blk;
        pqc_selene3_leech_encode_block(enc_blk, m24);
        m24 = 0U;
        (void)m24;
        for (j = 0U; j < 24U; j++) {
            v_comp[base + j] = pqc_selene3_compress_d(pqc_selene3_add_mod_q(tmp[base + j], (int16_t)enc_blk[j]), 5U);
        }
    }
    pqc_selene3_pack_v(&ct_out[1080U], v_comp);

    pqc_selene3_wipe(r_hat, sizeof(r_hat));
    pqc_selene3_wipe(e1, sizeof(e1));
    pqc_selene3_wipe(e2, sizeof(e2));
    pqc_selene3_wipe(acc, sizeof(acc));
    pqc_selene3_wipe(tmp, sizeof(tmp));
    pqc_selene3_wipe(enc_blk, sizeof(enc_blk));
    pqc_selene3_wipe(v_comp, sizeof(v_comp));
    pqc_selene3_wipe(u_comp, sizeof(u_comp));
}

static int pqc_selene3_keygen_derand_impl(uint8_t *pk, uint8_t *sk, const uint8_t *coins) {
    pqc_selene3_shake256_ctx xof;
    uint8_t param_id = 3U;
    uint8_t seed_copy[64];
    uint8_t g_buf[64];
    int16_t a_t[3][3][288];
    int16_t s_hat[3][288];
    int16_t t_hat[3][288];
    int16_t tmp[288];
    size_t r, c, i, j;

    if (pk == NULL || sk == NULL || coins == NULL) {
        return -1;
    }
    memcpy(seed_copy, coins, 64U);

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_g, sizeof(pqc_selene3_dom_g));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, &seed_copy[0], 32U);
    pqc_selene3_shake256_squeeze(&xof, g_buf, 64U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    for (r = 0U; r < 3U; r++) {
        for (c = 0U; c < 3U; c++) {
            pqc_selene3_sample_ntt(a_t[r][c], &g_buf[0], (uint8_t)r, (uint8_t)c, &xof);
        }
    }
    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(tmp, &g_buf[32], (uint8_t)i, &xof);
        pqc_selene3_ntt288(s_hat[i], tmp);
    }
    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(tmp, &g_buf[32], (uint8_t)(3U + i), &xof);
        pqc_selene3_ntt288(t_hat[i], tmp);
    }
    for (i = 0U; i < 3U; i++) {
        for (j = 0U; j < 3U; j++) {
            pqc_selene3_poly_mul_acc(t_hat[i], a_t[j][i], s_hat[j]);
        }
        pqc_selene3_pack_poly12(&pk[i * 432U], t_hat[i]);
    }
    memcpy(&pk[(size_t)3U * 432U], &g_buf[0], 32U);
    memcpy(sk, seed_copy, 64U);

    pqc_selene3_wipe(seed_copy, sizeof(seed_copy));
    pqc_selene3_wipe(g_buf, sizeof(g_buf));
    pqc_selene3_wipe(a_t, sizeof(a_t));
    pqc_selene3_wipe(s_hat, sizeof(s_hat));
    pqc_selene3_wipe(t_hat, sizeof(t_hat));
    pqc_selene3_wipe(tmp, sizeof(tmp));
    return 0;
}

static int pqc_selene3_encaps_derand_impl(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins) {
    pqc_selene3_shake256_ctx xof;
    uint8_t param_id = 3U;
    uint8_t msg[33];
    uint8_t h_pk[32];
    uint8_t kr[64];
    int16_t t_hat[3][288];
    int16_t a_t[3][3][288];
    uint32_t bad = 0U;
    size_t i, r, c;

    if (ct == NULL || ss == NULL || pk == NULL || coins == NULL) {
        return -1;
    }
    for (i = 0U; i < 3U; i++) {
        bad |= pqc_selene3_unpack_poly12_strict(t_hat[i], &pk[i * 432U]);
    }
    if (bad != 0U) {
        pqc_selene3_wipe(ct, 1245U);
        pqc_selene3_wipe(ss, 32U);
        pqc_selene3_wipe(t_hat, sizeof(t_hat));
        return -1;
    }

    for (r = 0U; r < 3U; r++) {
        for (c = 0U; c < 3U; c++) {
            pqc_selene3_sample_ntt(a_t[r][c], &pk[(size_t)3U * 432U], (uint8_t)r, (uint8_t)c, &xof);
        }
    }

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_pk, sizeof(pqc_selene3_dom_pk));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, pk, 1328U);
    pqc_selene3_shake256_squeeze(&xof, h_pk, 32U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    memcpy(msg, coins, 33U);
    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_h, sizeof(pqc_selene3_dom_h));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, msg, 33U);
    pqc_selene3_shake256_absorb(&xof, h_pk, 32U);
    pqc_selene3_shake256_squeeze(&xof, kr, 64U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    pqc_selene3_pke_encrypt(ct, &t_hat[0][0], &a_t[0][0][0], msg, &kr[32], &xof);

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_kdf, sizeof(pqc_selene3_dom_kdf));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, &kr[0], 32U);
    pqc_selene3_shake256_absorb(&xof, ct, 1245U);
    pqc_selene3_shake256_squeeze(&xof, ss, 32U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    pqc_selene3_wipe(msg, sizeof(msg));
    pqc_selene3_wipe(h_pk, sizeof(h_pk));
    pqc_selene3_wipe(kr, sizeof(kr));
    pqc_selene3_wipe(t_hat, sizeof(t_hat));
    pqc_selene3_wipe(a_t, sizeof(a_t));
    return 0;
}

static int pqc_selene3_decaps_impl(uint8_t *ss, const uint8_t *ct, const uint8_t *sk) {
    pqc_selene3_shake256_ctx xof;
    uint8_t param_id = 3U;
    uint8_t seed_copy[64];
    uint8_t g_buf[64];
    uint8_t pk_bytes[1328];
    uint8_t h_pk[32];
    uint8_t msg[33];
    uint8_t kr[64];
    uint8_t ct_prime[1245];
    uint8_t ss_ok[32];
    uint8_t ss_rej[32];
    int16_t a_t[3][3][288];
    int16_t s_hat[3][288];
    int16_t t_hat[3][288];
    int16_t u_hat[3][288];
    int16_t acc[288];
    int16_t tmp[288];
    uint16_t u_raw[288];
    uint16_t v_comp[264];
    uint16_t w_blk[24];
    int32_t cvp_work[512];
    uint32_t eq, sel_mask;
    size_t r, c, i, j, blk;

    if (ss == NULL || ct == NULL || sk == NULL) {
        return -1;
    }
    memcpy(seed_copy, sk, 64U);

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_g, sizeof(pqc_selene3_dom_g));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, &seed_copy[0], 32U);
    pqc_selene3_shake256_squeeze(&xof, g_buf, 64U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    for (r = 0U; r < 3U; r++) {
        for (c = 0U; c < 3U; c++) {
            pqc_selene3_sample_ntt(a_t[r][c], &g_buf[0], (uint8_t)r, (uint8_t)c, &xof);
        }
    }
    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(tmp, &g_buf[32], (uint8_t)i, &xof);
        pqc_selene3_ntt288(s_hat[i], tmp);
    }
    for (i = 0U; i < 3U; i++) {
        pqc_selene3_sample_cbd2(tmp, &g_buf[32], (uint8_t)(3U + i), &xof);
        pqc_selene3_ntt288(t_hat[i], tmp);
    }
    for (i = 0U; i < 3U; i++) {
        for (j = 0U; j < 3U; j++) {
            pqc_selene3_poly_mul_acc(t_hat[i], a_t[j][i], s_hat[j]);
        }
        pqc_selene3_pack_poly12(&pk_bytes[i * 432U], t_hat[i]);
    }
    memcpy(&pk_bytes[(size_t)3U * 432U], &g_buf[0], 32U);

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_pk, sizeof(pqc_selene3_dom_pk));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, pk_bytes, 1328U);
    pqc_selene3_shake256_squeeze(&xof, h_pk, 32U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    for (i = 0U; i < 3U; i++) {
        pqc_selene3_unpack_poly10(u_raw, &ct[i * 360U]);
        for (j = 0U; j < PQC_SELENE3_N; j++) {
            tmp[j] = pqc_selene3_decompress_d(u_raw[j], 10U);
        }
        pqc_selene3_ntt288(u_hat[i], tmp);
    }
    pqc_selene3_unpack_v(v_comp, &ct[1080U]);

    memset(acc, 0, sizeof(acc));
    for (j = 0U; j < 3U; j++) {
        pqc_selene3_poly_mul_acc(acc, s_hat[j], u_hat[j]);
    }
    pqc_selene3_intt288(tmp, acc);

    memset(cvp_work, 0, sizeof(cvp_work));
    for (blk = 0U; blk < PQC_SELENE3_LEECH_BLOCKS; blk++) {
        size_t base = 24U * blk;
        uint32_t m24;
        for (j = 0U; j < 24U; j++) {
            int16_t v_dec = pqc_selene3_decompress_d(v_comp[base + j], 5U);
            w_blk[j] = (uint16_t)pqc_selene3_sub_mod_q(v_dec, tmp[base + j]);
        }
        m24 = pqc_selene3_leech_decode_block(w_blk, cvp_work);
        pqc_selene3_store_le24(&msg[3U * blk], m24);
        m24 = 0U;
        (void)m24;
    }
    pqc_selene3_wipe(w_blk, sizeof(w_blk));

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_h, sizeof(pqc_selene3_dom_h));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, msg, 33U);
    pqc_selene3_shake256_absorb(&xof, h_pk, 32U);
    pqc_selene3_shake256_squeeze(&xof, kr, 64U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    pqc_selene3_pke_encrypt(ct_prime, &t_hat[0][0], &a_t[0][0][0], msg, &kr[32], &xof);

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_kdf, sizeof(pqc_selene3_dom_kdf));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, &kr[0], 32U);
    pqc_selene3_shake256_absorb(&xof, ct, 1245U);
    pqc_selene3_shake256_squeeze(&xof, ss_ok, 32U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    pqc_selene3_shake256_init(&xof);
    pqc_selene3_shake256_absorb(&xof, pqc_selene3_dom_rej, sizeof(pqc_selene3_dom_rej));
    pqc_selene3_shake256_absorb(&xof, &param_id, 1U);
    pqc_selene3_shake256_absorb(&xof, &seed_copy[32], 32U);
    pqc_selene3_shake256_absorb(&xof, ct, 1245U);
    pqc_selene3_shake256_squeeze(&xof, ss_rej, 32U);
    pqc_selene3_wipe(&xof, sizeof(xof));

    eq = pqc_selene3_ct_eq(ct, ct_prime, 1245U);
    sel_mask = (uint32_t)pqc_selene3_ct_mask_u64(eq) & 0xFFU;
    for (i = 0U; i < 32U; i++) {
        ss[i] = (uint8_t)(((uint32_t)ss_rej[i] & ~sel_mask) | ((uint32_t)ss_ok[i] & sel_mask));
    }

    pqc_selene3_wipe(seed_copy, sizeof(seed_copy));
    pqc_selene3_wipe(g_buf, sizeof(g_buf));
    pqc_selene3_wipe(pk_bytes, sizeof(pk_bytes));
    pqc_selene3_wipe(h_pk, sizeof(h_pk));
    pqc_selene3_wipe(msg, sizeof(msg));
    pqc_selene3_wipe(kr, sizeof(kr));
    pqc_selene3_wipe(ct_prime, sizeof(ct_prime));
    pqc_selene3_wipe(ss_ok, sizeof(ss_ok));
    pqc_selene3_wipe(ss_rej, sizeof(ss_rej));
    pqc_selene3_wipe(a_t, sizeof(a_t));
    pqc_selene3_wipe(s_hat, sizeof(s_hat));
    pqc_selene3_wipe(t_hat, sizeof(t_hat));
    pqc_selene3_wipe(u_hat, sizeof(u_hat));
    pqc_selene3_wipe(acc, sizeof(acc));
    pqc_selene3_wipe(tmp, sizeof(tmp));
    pqc_selene3_wipe(u_raw, sizeof(u_raw));
    pqc_selene3_wipe(v_comp, sizeof(v_comp));
    pqc_selene3_wipe(w_blk, sizeof(w_blk));
    pqc_selene3_wipe(cvp_work, sizeof(cvp_work));
    return 0;
}

static int pqc_selene3_os_rng(uint8_t *buf, size_t len) {
    if (len == 0U) {
        return 0;
    }
    if (buf == NULL) {
        return -1;
    }
#if defined(PQCLEAN_HAS_RANDOMBYTES)
    if (randombytes(buf, len) != 0) {
        pqc_selene3_wipe(buf, len);
        return -1;
    }
    return 0;
#elif defined(SELENE_EMBEDDED_IN_TEST)
    return selene_randombytes(buf, len);
#elif defined(_WIN32)
    {
        size_t off = 0U;
        while (off < len) {
            size_t rem = len - off;
            ULONG chunk = (rem > 0x40000000U) ? 0x40000000UL : (ULONG)rem;
            NTSTATUS st = BCryptGenRandom(NULL, buf + off, chunk, BCRYPT_USE_SYSTEM_PREFERRED_RNG);
            if (st < 0) {
                pqc_selene3_wipe(buf, len);
                return -1;
            }
            off += (size_t)chunk;
        }
        return 0;
    }
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
    arc4random_buf(buf, len);
    return 0;
#else
    {
        size_t off = 0U;
#if defined(PQC_SELENE3_HAS_SYS_RANDOM)
        while (off < len) {
            ssize_t got = getrandom(buf + off, len - off, 0U);
            if (got > 0) {
                off += (size_t)got;
            } else if (got < 0 && errno == EINTR) {
                continue;
            } else {
                break;
            }
        }
        if (off == len) {
            return 0;
        }
#endif
        {
            int fd = open("/dev/urandom", O_RDONLY); /* Flawfinder: ignore */
            if (fd < 0) {
                pqc_selene3_wipe(buf, len);
                return -1;
            }
            while (off < len) {
                ssize_t got = read(fd, buf + off, len - off); /* Flawfinder: ignore */
                if (got > 0) {
                    off += (size_t)got;
                } else if (got < 0 && errno == EINTR) {
                    continue;
                } else {
                    (void)close(fd);
                    pqc_selene3_wipe(buf, len);
                    return -1;
                }
            }
            (void)close(fd);
            return 0;
        }
    }
#endif
}

int PQCLEAN_SELENE3_CLEAN_crypto_kem_keypair_derand(
    uint8_t *pk, uint8_t *sk, const uint8_t *coins) {
    return pqc_selene3_keygen_derand_impl(pk, sk, coins);
}

int PQCLEAN_SELENE3_CLEAN_crypto_kem_keypair(uint8_t *pk, uint8_t *sk) {
    uint8_t seed[64];
    int rc;
    if (pk == NULL || sk == NULL) {
        return -1;
    }
    if (pqc_selene3_os_rng(seed, sizeof(seed)) != 0) {
        pqc_selene3_wipe(pk, 1328U);
        pqc_selene3_wipe(sk, 64U);
        return -1;
    }
    rc = pqc_selene3_keygen_derand_impl(pk, sk, seed);
    pqc_selene3_wipe(seed, sizeof(seed));
    return rc;
}

int PQCLEAN_SELENE3_CLEAN_crypto_kem_enc_derand(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins) {
    return pqc_selene3_encaps_derand_impl(ct, ss, pk, coins);
}

int PQCLEAN_SELENE3_CLEAN_crypto_kem_enc(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk) {
    uint8_t coins[33];
    int rc;
    if (ct == NULL || ss == NULL || pk == NULL) {
        return -1;
    }
    if (pqc_selene3_os_rng(coins, sizeof(coins)) != 0) {
        pqc_selene3_wipe(ct, 1245U);
        pqc_selene3_wipe(ss, 32U);
        return -1;
    }
    rc = pqc_selene3_encaps_derand_impl(ct, ss, pk, coins);
    pqc_selene3_wipe(coins, sizeof(coins));
    return rc;
}

int PQCLEAN_SELENE3_CLEAN_crypto_kem_dec(
    uint8_t *ss, const uint8_t *ct, const uint8_t *sk) {
    return pqc_selene3_decaps_impl(ss, ct, sk);
}
