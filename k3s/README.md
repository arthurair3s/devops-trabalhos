# Trabalho: Kubernetes com K3s

Cluster k3s (1 server + 2 agents, em VMs separadas via Vagrant+libvirt/KVM) hospedando
a API `one-map-interactive-api` (.NET) + Postgres.

## 0. Pré-requisitos no host

```bash
sudo pacman -S --needed libvirt qemu-full dnsmasq virt-install
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt,kvm $USER
yay -S --needed vagrant vagrant-libvirt
```

Saia e entre de novo na sessão (ou `newgrp libvirt`) pra pegar o grupo novo.

Se a VM não pegar IP, checar se o firewall (UFW) está bloqueando as bridges do libvirt:

```bash
sudo ufw allow in on virbr1
sudo ufw allow in on virbr2
sudo ufw route allow in on virbr1
sudo ufw route allow in on virbr2
sudo ufw reload
```

## 1. Subir o cluster

```bash
cd k3s/vagrant
./up.sh
```

`up.sh` sobe o server, instala o k3s, lê o `node-token`, sobe os 2 agents com esse
token e exporta o `kubeconfig` (`k3s/vagrant/kubeconfig`, fora do git).

```bash
export KUBECONFIG=$(pwd)/kubeconfig
kubectl get nodes
```

## 2. Build + push da imagem da API

```bash
git worktree add /tmp/one-map-api-build adiciona-health-checks-e-versao
cd /tmp/one-map-api-build
docker build -t arthurair3s/one-map-interactive-api:v1 .
docker login
docker push arthurair3s/one-map-interactive-api:v1
```

## 3. Aplicar os manifests

```bash
kubectl apply -f ../manifests/
kubectl get all,pvc,secret,configmap,hpa,resourcequota,limitrange -n one-map
```

## 4. Testar a API via Ingress (Traefik)

```bash
curl --resolve onemap.k3s.local:80:192.168.56.10 http://onemap.k3s.local/api/v1/islands
curl --resolve onemap.k3s.local:80:192.168.56.10 http://onemap.k3s.local/ready
```

## 5. Persistência do banco

```bash
curl --resolve onemap.k3s.local:80:192.168.56.10 -X POST http://onemap.k3s.local/api/v1/islands \
  -H "Content-Type: application/json" \
  -d '{"name":"Foosha Village","slug":"foosha-village","description":"...","coordinateX":0,"coordinateY":0,"coordinateZ":0,"rotationY":0,"scale":1,"modelUrl":"x","thumbnailUrl":"x","isActive":true}'

kubectl delete pod -n one-map postgres-0
kubectl wait --for=condition=ready pod/postgres-0 -n one-map --timeout=120s

curl --resolve onemap.k3s.local:80:192.168.56.10 http://onemap.k3s.local/api/v1/islands
```

## 6. Rolling update v1 → v2 e rollback

```bash
docker build -t arthurair3s/one-map-interactive-api:v2 /tmp/one-map-api-build
docker push arthurair3s/one-map-interactive-api:v2

kubectl set image deployment/api api=arthurair3s/one-map-interactive-api:v2 -n one-map
kubectl rollout status deployment/api -n one-map
curl --resolve onemap.k3s.local:80:192.168.56.10 http://onemap.k3s.local/version

kubectl rollout undo deployment/api -n one-map
kubectl rollout status deployment/api -n one-map
curl --resolve onemap.k3s.local:80:192.168.56.10 http://onemap.k3s.local/version
```
