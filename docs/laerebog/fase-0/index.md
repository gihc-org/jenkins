# Fase 0 – Miljø, git og grundlag

Tilbage til [Læringsstien](../index.md).

**Status:** Gennemført og lukket på erstatningsmaskinen 2026-12-05.

**Målet med fasen:** Et fungerende k3s-miljø og et git-repo, der kan rumme
resten af laboratoriet.

Fase 0 etablerer det miljø, som resten af laboratoriet bygger på. Noden er
`Ready`, systempods kører, de fem namespaces findes, og kubeconfig peger på den
nye lokale k3s.

## Læringsmål

Efter fasen kan du:

- forklare, hvordan `kubectl`, k3s' control plane, kubelet og containerd
  samarbejder;
- kontrollere klyngens node, systempods og namespaces;
- forklare hvad kubeconfig indeholder, og hvorfor den er host-lokal;
- skelne mellem ønsket tilstand i Kubernetes og den faktiske kørende tilstand;
- gemme rå kørselsbevis frem for at henvise til konfiguration;
- bruge fase 0's rollback med `--dry-run`, før en destruktiv kørsel overvejes.

## Forudsætninger

- Linux med Bash, `systemd` og `sudo`
- `curl`, `openssl`, `git` og `kubectl`
- netadgang til installation af k3s og Helm

## Baggrund

Teorien ligger midlertidigt i én baggrundsside, indtil den senere flyttes til
`docs/teori/`:

- [Komponenter og kæden fra klient til container](baggrund/overblik.md)

## Trin

| Trin | Handling | Status |
| --- | --- | --- |
| [1](01-forbered-repo-og-vaerktoejer.md) | Kontrollér git og nødvendige værktøjer | Gennemført 2026-12-04 |
| [2](02-bootstrap-k3s.md) | Bootstrap k3s, Helm, namespaces og hosts | Gennemført 2026-12-04 |
| [3](03-verificer-klynge-og-kubeconfig.md) | Verificér node, pods, namespaces og kubeconfig | Gennemført 2026-12-04 |
| [4](04-gem-bevis.md) | Gem rå output fra den faktiske kørsel | Gennemført 2026-12-04 |
| [5](05-rollback-dry-run.md) | Afprøv rollback med `--dry-run` | Gennemført 2026-12-05 |
| [6](06-forstaaelse-og-luk-fasen.md) | Besvar spørgsmål, dokumentér og luk fasen | Gennemført 2026-12-05 |

## Bevis

De rå kørsler ligger i [`docs/bevis/fase-0/`](../../bevis/fase-0/). Noden er
`Ready`, systempods kører, og de fem lab-namespaces findes.

## Fasen er færdig når

- k3s er bootstrappet og verificeret med kørende systempods;
- kubeconfig, namespaces og hosts-poster er kontrolleret;
- der findes rå bevis for den aktuelle maskine;
- rollback er afprøvet med `--dry-run`;
- forståelsesspørgsmålene er besvaret, og logbog samt `PLAN.md` er opdateret.

## Relateret

- [Containerd og Docker](../../referencer/containerd-og-docker.md)
- [Kubeconfig](../../referencer/kubeconfig.md)
- [k3s og k3d](../../referencer/k3s-og-k3d.md)
