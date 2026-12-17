#!/usr/bin/env bash
set -euo pipefail

# Generates an upload keystore for Google Play Console signing
# and writes android/key.properties (ignored by git).

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
KEYSTORE_PATH="$ROOT_DIR/android/app/upload-keystore.jks"
KEY_PROPS="$ROOT_DIR/android/key.properties"

if [ -f "$KEYSTORE_PATH" ]; then
  echo "Keystore already exists at $KEYSTORE_PATH"
  exit 1
fi

read -rsp "Enter keystore password (min 6 chars): " STORE_PASS
echo
read -rsp "Confirm keystore password: " STORE_PASS_CONFIRM
echo

if [ "$STORE_PASS" != "$STORE_PASS_CONFIRM" ]; then
  echo "Passwords do not match!"
  exit 1
fi

keytool -genkey -v \
  -keystore "$KEYSTORE_PATH" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload \
  -storepass "$STORE_PASS" \
  -keypass "$STORE_PASS" \
  -dname "CN=TaqaFit, OU=Mobile, O=TaqaFit, L=Algiers, ST=Algiers, C=DZ"

cat > "$KEY_PROPS" <<EOF
storePassword=$STORE_PASS
keyPassword=$STORE_PASS
keyAlias=upload
storeFile=upload-keystore.jks
EOF

echo "Done! Keep $KEYSTORE_PATH and $KEY_PROPS safe (never commit them to public git)."
echo "Now run: flutter build appbundle --release"
