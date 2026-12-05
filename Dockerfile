FROM alpine:3.22

RUN apk add --no-cache \
        libp11 \
        openssl \
        pcsc-lite-libs \
        yubico-piv-tool \
        yubico-piv-tool-libs

COPY --chmod=755 bin/ /usr/local/bin/
COPY opt/ /opt/
WORKDIR /mnt

ENV LANG=C \
    LC_ALL=C \
    OPENSSL_CONF=/opt/pkcs11.cnf

CMD ["/bin/sh"]
