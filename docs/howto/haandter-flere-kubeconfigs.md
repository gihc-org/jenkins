# Håndter flere kubeconfigs

**Mål:** Skift mellem klynger og identiteter uden at overskrive eksisterende
kubeconfig-filer.

**Forudsætninger:** Mindst én gyldig kubeconfig og `kubectl`.

## Inspicér aktiv adgang

```bash
kubectl config current-context
kubectl config get-contexts
kubectl config view --minify
```

Sæt et default namespace for det aktive context:

```bash
kubectl config set-context --current --namespace=jenkins
```

## Brug flere filer uden at flette dem fysisk

`KUBECONFIG` kan pege på en kolonsepareret liste, som `kubectl` læser som én
samlet konfiguration:

```bash
export KUBECONFIG="$HOME/.kube/config:$HOME/.kube/andet-lab.yaml"
kubectl config get-contexts
```

Vil man bevare en fysisk samlet fil, kan den bygges eksplicit:

```bash
kubectl config view --flatten > "$HOME/.kube/config-samlet"
```

## Forventet

Alle relevante contexts vises, og `current-context` peger på den klynge og
identitet, du arbejder med.

## Advarsel

`lab/k3s/bootstrap.sh` kopierer k3s' kubeconfig til `~/.kube/config`, når filen
mangler eller afviger. Den håndterer ikke en fletning af flere klynger.

`kubectl config view --raw` viser certifikater og nøgler. Behandl output som en
credential.

## Relateret

- [Kubeconfig](../teori/kubeconfig.md)
- [Kubeconfig overskriver eller giver uventet adgang](../runbooks/kubeconfig-overskriver-eller-giver-uventet-adgang.md)
