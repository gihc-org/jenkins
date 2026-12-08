# Komponenter og kæden fra klient til container

Tilbage til [Fase 0](../index.md).

> **Midlertidig placering:** Dette er teoriindhold, som blev flyttet mekanisk ud
> af det tidligere samlede faseark. I et senere migreringstrin flyttes det til
> `docs/teori/` og opdeles efter emne.

Fase 0 forbinder fire lag: kommandoværktøjerne på maskinen, Kubernetes-API'et,
k3s' control plane og container-runtimeen på noden.

| Komponent | Rolle i fasen |
| --- | --- |
| `k3s server` | Control plane og datastore samlet i én host-proces. API-server, scheduler og controller-manager kører ikke som pods |
| `kubectl` og kubeconfig | Klienten læser `~/.kube/config`, finder API-serveren på `127.0.0.1:6443` og sender ønsket tilstand ind som Kubernetes-objekter |
| Kubernetes API og controllere | Gemmer ønsket tilstand og arbejder løbende på at få den faktiske tilstand til at matche |
| kubelet og containerd | Kubelet på noden ser planlagte pods og får containerd til at hente og starte images |
| Namespace | Afgrænser labbets ressourcer, så Jenkins, Gitea, registry, Vault og monitoring senere får hver sin logiske gruppe |
| Helm | Klientværktøj til at pakke Kubernetes-manifester som charts; Fase 0 installerer værktøjet, men installer endnu ikke Jenkins |
| Traefik og `/etc/hosts` | `/etc/hosts` peger `*.lab.local` mod maskinen, mens Traefik senere modtager HTTP-trafik og videresender den gennem Kubernetes Services |

Kæden er:

1. `kubectl` læser kubeconfig og sender et API-kald.
2. `k3s server` gemmer den ønskede tilstand i sin datastore.
3. Fra samme host-proces vurderer scheduler og controllere, hvilke pods der skal
   oprettes.
4. Kubelet henter pod-specifikationen og beder containerd om at køre
   containerne.
5. En Service giver poddene et stabilt internt navn, og en Ingress kan senere
   eksponere dem gennem Traefik.

Det er værd at holde fast, at et `kubectl apply` kun ændrer ønsket tilstand.
Det er control loopene, kubelet og containerd, der omsætter den til kørende
pods. Netop derfor er `kubectl get nodes` og `kubectl get pods` kørselsbevis,
mens scripts og YAML alene er input.
