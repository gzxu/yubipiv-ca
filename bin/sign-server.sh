#!/bin/sh
set -ex

openssl ca \
  -config /opt/ca.cnf \
  -extfile /opt/server_ext.cnf \
  -extensions server_cert \
  -notext \
  "$@"
