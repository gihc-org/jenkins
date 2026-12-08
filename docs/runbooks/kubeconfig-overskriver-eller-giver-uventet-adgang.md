# Kubeconfig overskriver eller giver uventet adgang

**Symptomer:** Contexts mangler, den forkerte klynge er aktiv, eller klienten
har mere adgang end forventet.

**Relevant teori:** [Kubeconfig](../teori/kubeconfig.md)

## Første kontrol

```bash
kubectl config current-context
kubectl config get-contexts
kubectl config view --minify
echo "$KUBECONFIG"
ls -la ~/.kube/
```

Undersøg, om `KUBECONFIG` peger på flere filer, og om en tidligere kubeconfig
ligger som backup.

## Sandsynlige årsager

- Bootstrap har kopieret k3s-filen til `~/.kube/config`, fordi den manglede
  eller afveg.
- Flere kubeconfigs er blevet brugt uden `KUBECONFIG` eller `--kubeconfig`.
- En k3s admin-kubeconfig er medlem af `system:masters`, som RBAC ikke
  begrænser.

## Afhjælpning

Brug den relevante fil eksplicit, eller sæt en kolonsepareret `KUBECONFIG`:

```bash
export KUBECONFIG="$HOME/.kube/config:$HOME/.kube/andet-lab.yaml"
kubectl config get-contexts
```

Gendan kun en lokal k3s-kubeconfig fra den aktuelle maskines k3s-installation.
Kopiér aldrig en kubeconfig fra en anden maskine.

## Verificér

```bash
kubectl config current-context
kubectl config view --minify
kubectl auth whoami
```

Kontrollér, at klynge, identitet og namespace er de forventede.

## Sikkerhed

`kubectl config view --raw` viser certifikater og nøgler. Behandl output som en
credential, og del det ikke gennem logs eller chat.
