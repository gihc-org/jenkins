# Trin 3 – Verificér klynge og kubeconfig

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-04.

## Gør

```bash
kubectl get nodes -o wide
kubectl get pods -A -o wide
kubectl get namespaces
kubectl config view --minify
rg -n 'lab\.local|Jenkins-laboratorium' /etc/hosts
```

## Forventet

- Noden er `Ready` og har rollen `control-plane`.
- Systempods som coredns, Traefik, metrics-server og
  local-path-provisioner kører.
- Helm-installationsjobene er `Completed`; det er afsluttede engangsjob.
- De fem lab-namespaces er `Active`.
- Kubeconfig peger på `https://127.0.0.1:6443`.
- `*.lab.local`-posterne findes i `/etc/hosts`.

To restarts på `helm-install-traefik` var en del af den afsluttede
installationssekvens, ikke en kørende fejl.

## Hvorfor

Et script er input. Kørende pods, en `Ready` node og en fungerende kubeconfig
er beviset på, at control loops, kubelet og containerd har omsat den ønskede
tilstand.

## Skriv

Beviset ligger i:

- `docs/bevis/fase-0/nodes.txt`
- `docs/bevis/fase-0/pods.txt`
- `docs/bevis/fase-0/namespaces.txt`
- `docs/bevis/fase-0/kubeconfig.txt`
- `docs/bevis/fase-0/hosts.txt`

## Relateret

- [Kubernetes, k3s og runtime](../../teori/kubernetes-k3s-og-runtime.md)
- [Forrige trin](02-bootstrap-k3s.md)
- [Næste trin](04-gem-bevis.md)
