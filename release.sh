#!/bin/bash
# Called from the Baton source directory. Private key stays outside both repos.
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
key=${BATON_SIGNING_KEY:-$HOME/.config/baton-packages/preview.pem}
serial=${1:?supply a monotonically increasing release number}
[[ $serial =~ ^[1-9][0-9]{0,8}$ ]]
cmp "$repo/preview.pub" <(openssl pkey -in "$key" -pubout)
exec python3 "$repo/catalog.py" "$serial" --key "$key"
