#!/usr/bin/env bash
set -euo pipefail

SERVER_IP="$1"
TOKEN="$2"

if [ -z "${TOKEN}" ]; then
  echo "Token vazio — rode via up.sh, que primeiro sobe o server e só então os agents com o token." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq curl
fi

if ! command -v k3s >/dev/null 2>&1; then
  curl -sfL https://get.k3s.io | K3S_URL="https://${SERVER_IP}:6443" K3S_TOKEN="${TOKEN}" sh -
fi

echo "agent juntado ao server ${SERVER_IP}"
