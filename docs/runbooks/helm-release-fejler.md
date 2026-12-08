# Helm-release fejler eller hænger

**Symptomer:** `helm upgrade --install` giver fejl, eller release står som
`pending-install`, `pending-upgrade` eller `failed`.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:** [Helm-chart og release](../teori/helm-chart-og-release.md)

## Første kontrol

```bash
helm status jenkins -n jenkins
helm history jenkins -n jenkins
helm get manifest jenkins -n jenkins
kubectl get pods,statefulsets,pvc -n jenkins
kubectl get events -n jenkins --sort-by=.lastTimestamp
```

Render chartet igen med
[render og validér Jenkins-chartet](../howto/render-og-valider-jenkins-chart.md).

## Sandsynlige årsager

- Ugyldige values, JCasC-indhold eller plugin-konflikt.
- Image-tag eller plugin-version findes ikke.
- Ressourceknaphed gør, at controllerpodden ikke kan startes.
- PVC eller Secret mangler.

## Afhjælpning

Ret inputtet, og kør samme `helm upgrade --install` igen. Hvis en tidligere
revision var fungerende, kan `helm rollback` overvejes efter undersøgelse.
Uninstall er en destruktiv handling og kræver særskilt vurdering.

## Verificér

```bash
helm status jenkins -n jenkins
helm history jenkins -n jenkins
kubectl get pods -n jenkins
```

## Relateret

- [Jenkins CrashLoopBackOff](jenkins-crashloopbackoff.md)
- [Jenkins PVC Pending](jenkins-pvc-pending.md)
