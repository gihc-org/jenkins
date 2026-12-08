# Jenkins PVC Pending

**Symptom:** PVC'en for Jenkins forbliver `Pending`, og `jenkins-0` kan ikke
starte.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:**
[StatefulSet, PVC og ingress](../teori/statefulset-pvc-og-ingress.md)

## Første kontrol

```bash
kubectl get pvc -n jenkins
kubectl describe pvc -n jenkins
kubectl get pods -n kube-system | rg local-path
kubectl get storageclass
```

## Sandsynlige årsager

- `local-path-provisioner` kører ikke.
- Den anmodede StorageClass findes ikke.
- Noden er `NotReady`, eller der er ikke plads på disken.

## Afhjælpning

Ret provisioner, StorageClass eller nodekapacitet. Opret ikke manuelt en PV uden
at kende StorageClass og reclaim-policy, fordi det kan skabe en falsk fungerende
tilstand.

## Verificér

```bash
kubectl get pvc -n jenkins
kubectl get pods -n jenkins
```

PVC'en skal være `Bound`, og Jenkins-podden skal kunne gennemføre opstart.

## Relateret

- [Node NotReady](node-notready.md)
