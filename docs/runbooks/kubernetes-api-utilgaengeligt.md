# Kubernetes-API utilgængeligt

**Symptomer:** `connection refused`, timeout eller `Unauthorized` fra
`kubectl`, Helm og andre Kubernetes-klienter.

**Status:** Forberedt; ikke afprøvet som incident på erstatningsmaskinen.

**Relevant teori:** [Kubeconfig](../teori/kubeconfig.md)

## Første kontrol

```bash
kubectl config current-context
kubectl config view --minify
kubectl cluster-info
systemctl status k3s
sudo ss -ltnp | rg ':6443\b'
```

## Skel diagnose

- `connection refused` peger typisk på, at k3s eller API-serveren ikke lytter.
- Timeout kan pege på netværk, firewall eller forkert serveradresse.
- `Unauthorized` peger på forkert eller udløbet credential.
- `forbidden` betyder, at identiteten er kendt, men mangler RBAC-tilladelse.

## Afhjælpning

Kontrollér kubeconfig og k3s-tjenesten. Genskab kun den lokale kubeconfig fra
den aktuelle maskines k3s-installation; kopiér den ikke fra en anden maskine.

## Verificér

```bash
kubectl auth whoami
kubectl get nodes
helm list -A
```

## Relateret

- [Håndter flere kubeconfigs](../howto/haandter-flere-kubeconfigs.md)
