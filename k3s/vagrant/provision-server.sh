#!/usr/bin/env bash
set -euo pipefail

SERVER_IP="$1"

if ! command -v curl >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq curl
fi

if ! command -v k3s >/dev/null 2>&1; then
  curl -sfL https://get.k3s.io | sh -s - server \
    --node-ip="${SERVER_IP}" \
    --advertise-address="${SERVER_IP}" \
    --tls-san="${SERVER_IP}"
fi

echo "Aguardando o k3s ficar pronto..."
until sudo k3s kubectl get nodes >/dev/null 2>&1; do
  sleep 2
done

echo "k3s server pronto em ${SERVER_IP}"
