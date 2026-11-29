# Trabalho: Kubernetes com Minikube

Cluster Minikube com 3 nodes, API `one-map-interactive-api` publicada em dois ambientes
isolados (`dev` e `hom`) via namespaces, cada um num node diferente.

Sem banco de dados: os probes (liveness e readiness) apontam para `/health`, e a
carga/HPA/self-healing são demonstrados sobre esse endpoint.

## 1. Subir o cluster

```bash
minikube start --nodes 3 --driver=docker --cpus=2 --memory=1800mb --profile minikube
minikube addons enable ingress --profile minikube
minikube addons enable metrics-server --profile minikube
```

Se os containers dos nodes não resolverem DNS externo, apontar o resolver direto pro
público:

```bash
for node in minikube minikube-m02 minikube-m03; do
  docker exec "$node" sh -c "printf 'nameserver 8.8.8.8\nnameserver 1.1.1.1\n' > /etc/resolv.conf"
done
```

## 2. Labels dos nodes (nodeAffinity)

```bash
kubectl label node minikube-m02 env=dev
kubectl label node minikube-m03 env=hom
```

## 3. Build + push da imagem

Mesma imagem do trabalho de K3s (branch `adiciona-health-checks-e-versao` do
`one-map-interactive-api`):

```bash
docker push arthurair3s/one-map-interactive-api:v1
```

## 4. Aplicar os manifests

```bash
kubectl apply -f manifests/dev/
kubectl apply -f manifests/hom/
kubectl get pods -n dev -o wide
kubectl get pods -n hom -o wide
```

## 5. Testar via Ingress

```bash
minikube ip --profile minikube
# adicionar ao /etc/hosts do host: "<ip> dev.local hom.local"
curl http://dev.local/health
curl http://hom.local/health
```

## 6. Gerar carga e mostrar o HPA escalando

```bash
kubectl run load-gen -n dev --image=busybox:1.36 --restart=Never --overrides='
{
  "spec": {
    "containers": [{
      "name": "load-gen", "image": "busybox:1.36",
      "command": ["/bin/sh", "-c", "for i in $(seq 1 150); do (while true; do wget -q -O- http://api/health >/dev/null; done) & done; sleep 300"],
      "resources": {"requests": {"cpu": "50m", "memory": "32Mi"}, "limits": {"cpu": "800m", "memory": "128Mi"}}
    }]
  }
}'

kubectl get hpa api -n dev -w
```

## 7. Self-healing

```bash
kubectl delete pod -n dev -l app=api
kubectl get pods -n dev -w
```
