#!/bin/bash
# sign_apk.sh IN OUT: signs an APK with the release key. INGUN_SIGNING_KEY holds
# the key (PKCS#8, base64); its certificate is public and lives in the repository.
# Until it is there, a certificate for the key is made and printed, to be committed;
# a release is refused, because every version must carry the same certificate.
set -euo pipefail
cd "$(dirname "$0")/.."
BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf %s "$INGUN_SIGNING_KEY" | tr -d '[:space:]' | base64 -d > "$T/key.pk8"
C=android/signing/cert.pem
if [ ! -f $C ]; then
  [ "${GITHUB_EVENT_NAME:-}" != release ] || { echo "::error::Commit $C first."; exit 1; }
  C=$T/cert.pem
  openssl req -x509 -new -sha256 -days 18250 -subj "/CN=IngUn Media/O=IngUn Soft Tech" \
    -key <(openssl pkey -inform DER -in "$T/key.pk8") -out "$C"
  echo "Certificate for android/signing/cert.pem:"; cat "$C"
fi
"$BT/zipalign" -f -P 16 4 "$1" "$T/aligned.apk"
"$BT/apksigner" sign --key "$T/key.pk8" --cert "$C" --out "$2" "$T/aligned.apk"
rm -f "$2.idsig"
"$BT/apksigner" verify --min-sdk-version 24 --print-certs "$2" | grep "SHA-256"
