#!/bin/sh
set -ex

openssl ca \
  -config /opt/ca.cnf \
  -extfile /opt/client_ext.cnf \
  -extensions client_cert \
  -notext \
  "$@"
