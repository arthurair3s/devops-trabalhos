#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

SERVER_IP="192.168.56.10"
KUBECONFIG_OUT="$(dirname "$0")/kubeconfig"

echo "==> Subindo o server e instalando o k3s nele"
vagrant up k3s-server

echo "==> Lendo o node-token gerado pelo server"
TOKEN="$(vagrant ssh k3s-server -c 'sudo cat /var/lib/rancher/k3s/server/node-token' | tr -d '\r\n')"

echo "==> Subindo os agents e juntando ao cluster com o token"
K3S_TOKEN="${TOKEN}" vagrant up k3s-agent-1 k3s-agent-2

echo "==> Exportando o kubeconfig pro host (${KUBECONFIG_OUT})"
vagrant ssh k3s-server -c 'sudo cat /etc/rancher/k3s/k3s.yaml' \
  | sed "s/127.0.0.1/${SERVER_IP}/" > "${KUBECONFIG_OUT}"
chmod 600 "${KUBECONFIG_OUT}"

echo "==> Pronto. Use: export KUBECONFIG=${KUBECONFIG_OUT}"
KUBECONFIG="${KUBECONFIG_OUT}" kubectl get nodes
