# Indsaml kørselsbevis

**Mål:** Gemme det rå output, som viser den faktiske tilstand efter en
verifikation.

## Gør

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
```

Ved versionsbevis:

```bash
{
  command -v k3s kubectl helm
  k3s --version
  kubectl version --client
  helm version
} > docs/bevis/fase-0/tool-versions.txt
```

## Forventet

Filerne indeholder output fra den kørsel, de beskriver. Tilføj gerne en
kommentarlinje med dato, maskine og kommando, når en ny kørsel gemmes.

## Sikkerhed

Gem aldrig passwordværdier, private nøgler eller fuld kubeconfig. For Secret er
det tilstrækkeligt at gemme nøglenavnene.

## Lærebog

- [Fase 0, trin 4 – Gem rå bevis](../laerebog/fase-0/04-gem-bevis.md)
