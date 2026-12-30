/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef SUPERCOP_CRYPTO_KEM_SELENE5_CRYPTO_KEM_H
#define SUPERCOP_CRYPTO_KEM_SELENE5_CRYPTO_KEM_H

#include "api.h"

#define crypto_kem_SECRETKEYBYTES  CRYPTO_SECRETKEYBYTES
#define crypto_kem_PUBLICKEYBYTES  CRYPTO_PUBLICKEYBYTES
#define crypto_kem_CIPHERTEXTBYTES CRYPTO_CIPHERTEXTBYTES
#define crypto_kem_BYTES           CRYPTO_BYTES
#define crypto_kem_PRIMITIVE       "selene5"
#define crypto_kem_IMPLEMENTATION  "crypto_kem/selene5/ref"
#define crypto_kem_VERSION         CRYPTO_VERSION

#endif /* SUPERCOP_CRYPTO_KEM_SELENE5_CRYPTO_KEM_H */
