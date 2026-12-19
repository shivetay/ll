#!/usr/bin/env bash
# Weryfikacja pobranego pliku bez klucza prywatnego i bez przebudowywania AAB.
set -euo pipefail
folder=$1
aab="$folder/Lockpick-Lords-internal.aab"
tmp=$(mktemp -d "$RUNNER_TEMP/ll032.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
keytool -printcert -rfc -jarfile "$aab" > "$tmp/signer.pem"
test "$(grep -c 'BEGIN CERTIFICATE' "$tmp/signer.pem")" = 1
openssl x509 -in "$tmp/signer.pem" -outform DER -out "$tmp/signer.der"
certificate=$(sha256sum "$tmp/signer.der" | cut -d' ' -f1)
keytool -importcert -noprompt -file "$tmp/signer.der" -alias candidate \
  -keystore "$tmp/trust.p12" -storepass changeit
jarsigner -verify -strict -keystore "$tmp/trust.p12" -storepass changeit "$aab" candidate
python3 -B scripts/android/internal.py "$2" "$folder" "$certificate"
