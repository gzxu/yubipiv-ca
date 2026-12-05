#!/bin/sh
set -ex

mkdir -p /mnt/newcerts && [ -f /mnt/index.txt ] || touch /mnt/index.txt

yubico-piv-tool \
  --action=generate \
  --slot=9c \
  --algorithm=ECCP384 \
  --pin-policy=always \
  --touch-policy=always

openssl req \
  -config /opt/ca-req.cnf \
  -key "pkcs11:id=%02;type=private" \
  -new \
  -x509 \
  -not_before 20260101000000Z \
  -not_after 20561231000000Z \
  -out /mnt/ca.pem

yubico-piv-tool \
  --action=import-certificate \
  --slot=9c \
  --input=/mnt/ca.pem
