#!/usr/bin/env bash

set -euo pipefail

PASSWORD="$(openssl rand -base64 32 | tr -dc 'A-Za-z0-9!@#$%^&*' | head -c 24)"

echo
echo "Generated password:"
echo
echo "${PASSWORD}"
echo
echo "Store it in your secret manager."
echo "Do NOT commit it to Git."