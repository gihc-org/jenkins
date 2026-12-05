# Fase 0 – Miljø, git og grundlag ✅ gennemført

Tilbage til [PLAN.md](../../PLAN.md). Fasen blev gennemført på den oprindelige
laptop, og runtime-delen er nu genopbygget på erstatningsmaskinen. Noden er
`Ready`, systempods kører, de fem namespaces findes, og kubeconfig peger på den
nye lokale k3s.

## Mål

Et fungerende k3s-miljø og et git-repo, der kan rumme resten.

## Teori

Fase 0 forbinder fire lag: kommandoværktøjerne på maskinen, Kubernetes-API'et,
k3s' control plane og container-runtimeen på noden.

| Komponent | Rolle i fasen |
| --- | --- |
| `k3s server` | Control plane og datastore samlet i én host-proces. API-server, scheduler og controller-manager kører ikke som pods |
| `kubectl` og kubeconfig | Klienten læser `~/.kube/config`, finder API-serveren på `127.0.0.1:6443` og sender ønsket tilstand ind som Kubernetes-objekter |
| Kubernetes API og controllere | Gemmer ønsket tilstand og arbejder løbende på at få den faktiske tilstand til at matche |
| kubelet og containerd | Kubelet på noden ser planlagte pods og får containerd til at hente og starte images |
| Namespace | Afgrænser labbets ressourcer, så Jenkins, Gitea, registry, Vault og monitoring senere får hver sin logiske gruppe |
| Helm | Klientværktøj til at pakke Kubernetes-manifester som charts; Fase 0 installerer værktøjet, men installerer endnu ikke Jenkins |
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

## Opgaver

- [x] Projekt og git-historik er flyttet til erstatningsmaskinen
- [x] Kontroller `curl`, `openssl`, `git` og `kubectl`
- [x] Installér `kubectl`
- [x] Kør `./lab/k3s/bootstrap.sh --with-hosts`
- [x] Bekræft med `kubectl get nodes` og `kubectl get pods -A`
- [x] Bekræft at `~/.kube/config` blev oprettet
- [x] Gem værktøjsversioner, node-, pods-, namespaces-, hosts- og kubeconfig-bevis
- [x] Rollback med `--dry-run` dokumenteret med rå output (2026-12-05)
- [x] Forståelsesspørgsmål besvaret med egne ord (2026-12-05)

Beviset kan genskabes med:

```bash
mkdir -p docs/bevis/fase-0
kubectl get nodes            > docs/bevis/fase-0/nodes.txt
kubectl get pods -A          > docs/bevis/fase-0/pods.txt
helm version                 > docs/bevis/fase-0/helm-version.txt
git log --oneline            > docs/bevis/fase-0/git-log.txt
```

## Bevis og dokumentationsstatus

Beviset er **kørslen**, ikke scriptet: `docs/bevis/fase-0/nodes.txt` skal vise
noden som `Ready`, og `pods.txt` skal vise systempods som `Running`.

Den nye maskines kørsel er dokumenteret i:

- `docs/bevis/fase-0/nodes.txt` – noden `kristian-80xr` er `Ready`.
- `docs/bevis/fase-0/pods.txt` – coredns, Traefik, metrics-server og
  local-path-provisioner kører; Helm-installationsjobene er `Completed`.
- `docs/bevis/fase-0/namespaces.txt` – alle fem lab-namespaces er `Active`.
- `docs/bevis/fase-0/tool-versions.txt` – k3s/kubectl `v1.37.3` og Helm
  `v3.22.1`.
- `docs/bevis/fase-0/kubeconfig.txt` – kubeconfig er privat og peger på
  `https://127.0.0.1:6443`.
- `docs/bevis/fase-0/hosts.txt` – `*.lab.local`-posterne er til stede.
- `docs/bevis/fase-0/git-log.txt` – det aktuelle git-grundlag.

To `Completed` pods og to restarts på `helm-install-traefik` er en afsluttet
installationssekvens, ikke kørende fejl. Rollback-dry-run og
forståelsesspørgsmålene er gennemført 2026-12-05, og Fase 0 er dermed lukket.

## Rollback

Fasen kan rulles tilbage med [lab/k3s/rollback.sh](../../lab/k3s/rollback.sh).
Den fjerner namespaces, `*.lab.local`-linjerne i `/etc/hosts`, den
k3s-genererede kubeconfig og til sidst selve k3s.

```bash
./lab/k3s/rollback.sh --dry-run     # se hvad der ville ske – kør altid denne først
./lab/k3s/rollback.sh --keep-k3s    # behold klyngen, fjern kun lab-namespaces + hosts
./lab/k3s/rollback.sh               # fuld rollback (spørger om bekræftelse)
```

Bevis for rollback: udskriften af `--dry-run` ligger i
`docs/bevis/fase-0/rollback-dryrun.txt`. Kørslen 2026-12-05 viste en fuld
rollback af k3s, hosts-linjerne og kubeconfig som planlagte handlinger. Alle
destruktive kommandoer blev vist med `(dry-run)` og udførtes ikke. En faktisk
rollback på den oprindelige maskine er nævnt i logbogen, men opfylder ikke
kravet om den arkiverede dry-run.

## Forståelsesspørgsmål

Disse korte svar bevarer den personlige genkaldelse. Den uddybende viden og
fejlfindingen ligger i emneopdelte referencer, som er lettere at slå op i under
arbejde.

1. Hvad er forskellen på containerd og Docker, og hvorfor har k3s ikke brug for
   en Docker-daemon?

   **Kort svar:** Docker er en udviklerplatform oven på containerd. Kubernetes
   bruger runtime-delen gennem CRI, og k3s har containerd indbygget. En separat
   Docker-daemon ville derfor være et ekstra lag uden værdi for kubelet.

   **Uddybning:** [Containerd og Docker](../referencer/containerd-og-docker.md)

2. Hvad er `kubeconfig` for noget, og hvad peger `~/.kube/config` på efter
   bootstrap?

   **Kort svar:** Kubeconfig er klientens adressebog og nøglering: clusters,
   users og contexts. Bootstrap kopierer k3s' admin-kubeconfig til
   `~/.kube/config`, og den peger på `https://127.0.0.1:6443`.

   **Uddybning:** [Kubeconfig](../referencer/kubeconfig.md)

3. Hvorfor er k3s et bedre valg end k3d på netop denne maskine?

   **Kort svar:** k3d er k3s i Docker og kræver en daemon, som maskinen ikke
   har. k3s på hosten bruger mindre RAM, bevarer PVC-data på hostens disk og
   giver en fejlsøgning, der ligner en rigtig Kubernetes-node.

   **Uddybning:** [k3s og k3d](../referencer/k3s-og-k3d.md)

## Læs om det

- k3s: <https://docs.k3s.io/>
- Kubernetes-grundbegreber: <https://kubernetes.io/docs/tutorials/kubernetes-basics/>
- Jenkins-handbogen (baggrund for resten): <https://www.jenkins.io/doc/book/>
