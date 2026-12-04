# Fase 0 – Miljø, git og grundlag ⚠️ gennemført i praksis

Tilbage til [PLAN.md](../../PLAN.md). Miljøet er etableret, men fasen er ikke
formelt lukket, fordi bevis- og selvtestdelene nedenfor stadig mangler. Næste
aktive skridt står i [fase-1.md](fase-1.md).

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

- [x] `git init`
- [x] `./lab/k3s/bootstrap.sh --with-hosts`
- [x] Bekræftet med `kubectl get nodes`
- [x] Første commits lagt (se `git log --oneline`)
- [ ] Rollback med `--dry-run` dokumenteret med rå output (se nedenfor)
- [ ] Selvtest besvaret med egne ord

Fang det sidste, så fasen er dokumenteret færdig:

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

Miljøopbygningen er gennemført, men følgende rå beviser er ikke bevaret i git:

- Node klar (`Ready`) og systempods (`Running`): bekræftet under opbygningen,
  men `docs/bevis/fase-0/` findes ikke.
- Helm-version: miljøfakta i `AGENTS.md`, men der mangler et gemt output fra
  `helm version`.
- Git-historik: kan genskabes med `git log --oneline`, men der mangler et
  frosset bevis fra faseafslutningen.
- Rollback: selve rollback-forløbet er beskrevet i `docs/logbog.md`
  (2026-10-07), men den krævede `--dry-run`-udskrift er ikke gemt.

Fasen markeres derfor som gennemført i praksis og ikke formelt lukket. Manglende
beviser må ikke erstattes med påstande eller konstrueret output.

## Rollback

Fasen kan rulles tilbage med [lab/k3s/rollback.sh](../../lab/k3s/rollback.sh).
Den fjerner namespaces, `*.lab.local`-linjerne i `/etc/hosts`, den
k3s-genererede kubeconfig og til sidst selve k3s.

```bash
./lab/k3s/rollback.sh --dry-run     # se hvad der ville ske – kør altid denne først
./lab/k3s/rollback.sh --keep-k3s    # behold klyngen, fjern kun lab-namespaces + hosts
./lab/k3s/rollback.sh               # fuld rollback (spørger om bekræftelse)
```

Bevis for rollback: læg udskriften af `--dry-run` i
`docs/bevis/fase-0/rollback-dryrun.txt` og notér resultatet her. En faktisk
rollback er nævnt i logbogen, men opfylder ikke kravet om en arkiveret dry-run.

## Selvtest

Svar med egne ord. Slå først op bagefter – hele pointen er, om du kan det uden.

1. Hvad er forskellen på containerd og Docker, og hvorfor har k3s ikke brug for
   en Docker-daemon?
   >
2. Hvad er `kubeconfig` for noget, og hvad peger `~/.kube/config` på efter
   bootstrap?
   >
3. Hvorfor er k3s et bedre valg end k3d på netop denne maskine?
   >

## Læs om det

- k3s: <https://docs.k3s.io/>
- Kubernetes-grundbegreber: <https://kubernetes.io/docs/tutorials/kubernetes-basics/>
- Jenkins-handbogen (baggrund for resten): <https://www.jenkins.io/doc/book/>
