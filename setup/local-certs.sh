#!/usr/bin/env bash

validate_local_cert_dir() {
  local cert_dir="$1"
  local cert_file

  shopt -s nullglob
  for cert_file in "$cert_dir"/*.crt "$cert_dir"/*.pem; do
    if [[ ! -s "$cert_file" ]]; then
      echo "ERROR: Local certificate file '$cert_file' is empty."
      echo "Replace it with a valid PEM certificate or remove it before starting the stack."
      return 1
    fi

    if ! openssl x509 -in "$cert_file" -noout >/dev/null 2>&1; then
      echo "ERROR: Local certificate file '$cert_file' is not a valid PEM certificate."
      echo "Export the certificate in PEM format or remove it before starting the stack."
      return 1
    fi
  done
  shopt -u nullglob

  return 0
}