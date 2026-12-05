# yubipiv-ca

Alpine image with `yubico-piv-tool` and OpenSSL's libp11 PKCS#11 provider for
using a YubiKey PIV slot as a small CA.

[中文说明](README.zh.md)

```sh
podman build -t ghcr.io/gzxu/yubipiv-ca:latest .
# podman pull ghcr.io/gzxu/yubipiv-ca:latest

podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest
```

## Initialize the CA

```sh
podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest init.sh
```

## Create and sign a server certificate

```sh
cat << 'EOF' > ./server_san.cnf
[ alt_names ]
DNS.1 = api.example.local
DNS.2 = localhost
IP.1  = 127.0.0.1
EOF

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:secp384r1 \
  -out ./server.key

openssl req \
  -new \
  -key ./server.key \
  -sha384 \
  -subj "/C=CN/O=MyLocalOrg/CN=api.example.local" \
  -out ./server.csr

podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest \
  sign-server.sh \
  -days 365 \
  -in ./server.csr \
  -out ./server.pem
```

## Create and sign a client certificate

```sh
openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:secp384r1 \
  -out ./client.key

openssl req \
  -new \
  -key ./client.key \
  -sha384 \
  -subj "/C=CN/O=MyLocalOrg/CN=client-01" \
  -out ./client.csr

podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest \
  sign-client.sh \
  -days 365 \
  -in ./client.csr \
  -out ./client.pem
```
