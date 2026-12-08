# Trin 4 – Gem rå bevis

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-04.

## Gør

Gem output fra den kørsel, der faktisk blev verificeret:

```bash
mkdir -p docs/bevis/fase-0
kubectl get nodes -o wide > docs/bevis/fase-0/nodes.txt
kubectl get pods -A -o wide > docs/bevis/fase-0/pods.txt
kubectl get namespaces > docs/bevis/fase-0/namespaces.txt
stat -c '%A %U:%G %n' ~/.kube/config > docs/bevis/fase-0/kubeconfig.txt
kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}{"\n"}' \
  >> docs/bevis/fase-0/kubeconfig.txt
rg -n 'lab\.local|Jenkins-laboratorium' /etc/hosts > docs/bevis/fase-0/hosts.txt
git log --oneline -10 > docs/bevis/fase-0/git-log.txt

{
  command -v k3s kubectl helm
  k3s --version
  kubectl version --client
  helm version
} > docs/bevis/fase-0/tool-versions.txt
```

## Forventet

Bevisfilerne viser den samme tilstand som verifikationen i trin 3. Filen
`nodes.txt` viser noden som `Ready`, og `pods.txt` viser de kørende systempods.

## Hvorfor

Konfiguration er input; kørslen er beviset. Uden det rå output kan man senere
ikke se forskel på den ønskede opsætning og den maskintilstand, der faktisk blev
observeret.

## Skriv

Den nye maskines kørsel er dokumenteret i:

- `docs/bevis/fase-0/nodes.txt` – noden `kristian-80xr` er `Ready`.
- `docs/bevis/fase-0/pods.txt` – systempods kører, og
  Helm-installationsjobene er `Completed`.
- `docs/bevis/fase-0/namespaces.txt` – alle fem lab-namespaces er `Active`.
- `docs/bevis/fase-0/tool-versions.txt` – k3s/kubectl `v1.37.3` og Helm
  `v3.22.1`.
- `docs/bevis/fase-0/kubeconfig.txt` – kubeconfig er privat og peger på
  `https://127.0.0.1:6443`.
- `docs/bevis/fase-0/hosts.txt` – `*.lab.local`-posterne er til stede.
- `docs/bevis/fase-0/git-log.txt` – det aktuelle git-grundlag.

## Relateret

- [How-to: Indsaml kørselsbevis](../../howto/indsaml-bevis.md)
- [Forrige trin](03-verificer-klynge-og-kubeconfig.md)
- [Næste trin](05-rollback-dry-run.md)
