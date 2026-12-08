# Fase 0 – Miljø, git og grundlag

Fase 0 etablerer det miljø, som resten af laboratoriet bygger på. Fasen er
afsluttet på erstatningsmaskinen 2026-12-05.

> **Migreringsstatus:** Dette er en ny faseindgang. Det fulde, nuværende faseark
> ligger fortsat i [faser/fase-0.md](../../faser/fase-0.md) og er den kanoniske
> arbejdsinstruktion, indtil indholdet er opdelt.

## Læringsmål

Efter fasen kan du:

- forklare, hvordan `kubectl`, k3s' control plane, kubelet og containerd
  samarbejder;
- kontrollere klyngens node, systempods og namespaces;
- forklare hvad kubeconfig indeholder, og hvorfor den er host-lokal;
- skelne mellem ønsket tilstand i Kubernetes og den faktiske kørende tilstand;
- bruge fase 0's rollback med `--dry-run`, før en destruktiv kørsel overvejes.

## Forudsætninger

- Linux med Bash, `systemd` og `sudo`
- `curl`, `openssl`, `git` og `kubectl`
- netadgang til installation af k3s og Helm

## Forløbet

Fasearket dækker:

1. kontrol af værktøjer og git-grundlag;
2. bootstrap af k3s og Helm;
3. verifikation af node, pods, namespaces og kubeconfig;
4. opsamling af rå bevis;
5. rollback-dry-run og forståelsesspørgsmål.

## Bevis

De rå kørsler ligger i [`docs/bevis/fase-0/`](../../bevis/fase-0/). Noden er
`Ready`, systempods kører, og de fem lab-namespaces findes.

## Gå til den fulde instruktion

- [Fase 0 – Miljø, git og grundlag](../../faser/fase-0.md)
- [Containerd og Docker](../../referencer/containerd-og-docker.md)
- [Kubeconfig](../../referencer/kubeconfig.md)
- [k3s og k3d](../../referencer/k3s-og-k3d.md)
