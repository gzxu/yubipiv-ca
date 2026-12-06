#!/bin/sh
set -ex

SUBJ=""
DAYS="365"
OUT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --subj=*)
      SUBJ="${1#*=}"
      shift
      ;;
    --days=*)
      DAYS="${1#*=}"
      shift
      ;;
    --out=*)
      OUT="${1#*=}"
      shift
      ;;
    *)
      exit 1
      ;;
  esac
done

[ -n "$SUBJ" ] || exit 1
[ -n "$DAYS" ] || exit 1
[ -n "$OUT" ] || exit 1

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT INT TERM
chmod 700 "$TMPDIR"

yubico-piv-tool \
  --action=read-certificate \
  --slot=9c \
  --output="$TMPDIR/ca.pem"

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:secp384r1 \
  -out "$TMPDIR/client.key"

openssl req \
  -new \
  -key "$TMPDIR/client.key" \
  -sha384 \
  -subj "$SUBJ" \
  -out "$TMPDIR/client.csr"

openssl ca \
  -config /opt/ca.cnf \
  -extfile /opt/client_ext.cnf \
  -extensions client_cert \
  -notext \
  -days "$DAYS" \
  -in "$TMPDIR/client.csr" \
  -out "$TMPDIR/client.pem"

openssl pkcs12 -export \
  -inkey "$TMPDIR/client.key" \
  -in "$TMPDIR/client.pem" \
  -certfile "$TMPDIR/ca.pem" \
  -out "$OUT"

chmod 600 "$OUT"
echo "Created: $OUT"
