# yubipiv-ca

基于 Alpine 的镜像，包含 `yubico-piv-tool` 和 OpenSSL 的 libp11 PKCS#11
provider，用 YubiKey 的 PIV 槽位充当小型 CA。

[English](README.md)

```sh
podman build -t ghcr.io/gzxu/yubipiv-ca:latest .
# podman pull ghcr.io/gzxu/yubipiv-ca:latest

podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest
```

## 初始化 CA

```sh
podman run --rm -it \
  -v /run/pcscd:/run/pcscd:ro \
  -v "$PWD:/mnt" \
  ghcr.io/gzxu/yubipiv-ca:latest init.sh
```

## 生成并签发服务器证书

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

## 生成并签发客户端证书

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
