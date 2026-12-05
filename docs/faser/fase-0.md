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
- [x] Selvtest besvaret med egne ord (2026-12-05)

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
installationssekvens, ikke kørende fejl. Rollback-dry-run og selvtest er
gennemført 2026-12-05, og Fase 0 er dermed lukket.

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

## Selvtest

Svar med egne ord. Slå først op bagefter – hele pointen er, om du kan det uden.

1. Hvad er forskellen på containerd og Docker, og hvorfor har k3s ikke brug for
   en Docker-daemon?

   **Svar:** Docker er en hel platform med CLI, image-build, netværk, volumes
   og compose oven på en daemon. Containerd er container-runtime'en, som henter
   og udpakker images, håndterer snapshots og starter containere via `runc`,
   som er den egentlige OCI-runtime. Docker har selv brugt containerd siden
   2016, så containerd er den del af Docker, som Kubernetes har brug for:

   ```text
   docker CLI → dockerd → containerd → runc → container
   kubelet    → (CRI)   → containerd → runc → container
   ```

   Kubelet taler med runtimes gennem CRI, og containerd implementerer CRI
   direkte. Docker gør ikke og krævede tidligere oversætterlaget `dockershim`,
   som blev fjernet fra Kubernetes i 1.24. k3s har containerd indbygget,
   starter sin egen containerd og taler CRI med den over en unix socket.
   `dockerd` ville derfor være et ekstra lag med build-værktøj, compose og
   swarm, som kubelet ikke bruger, og som koster RAM, afhængigheder og
   angrebsflade.

   Images er stadig kompatible, fordi de følger OCI-standarden. På en k3s-node
   bruges eksempelvis `k3s crictl ps`, `k3s crictl logs` og
   `k3s crictl images` til fejlfinding. Lokale images skal importeres med
   `k3s ctr images import`, fordi containerd og en eventuel Docker-installation
   ikke deler image-store. k3s kan fortsat tvinges til Docker med den
   eksperimentelle `--docker`-option, som bruger `cri-dockerd`, men det er
   sjældent ønsket.

   Interviewformulering: "Docker er en developer-platform oven på containerd;
   Kubernetes har kun brug for runtime-delen, og den taler CRI direkte.
   `dockershim` blev fjernet i 1.24, så Docker-daemonen er rent overhead på en
   node."

2. Hvad er `kubeconfig` for noget, og hvad peger `~/.kube/config` på efter
   bootstrap?

   **Svar:** kubeconfig er en klient-side YAML-fil, som fortæller, hvor
   API-serveren er, og hvilken identitet klienten bruger. Den er ikke et
   Kubernetes-objekt og findes kun på klientmaskinen. `kubectl`, Helm og andre
   klienter læser den. Filen indeholder `clusters` med server-URL og
   CA-certifikat, `users` med klientcertifikat og nøgle eller et token,
   `contexts` som parrer en cluster med en bruger og et namespace, samt
   `current-context`, som vælger den aktive parring. Et context er altså et
   navngivet "hvor" og "hvem".

   Opslagsrækkefølgen er `--kubeconfig <fil>`, derefter `$KUBECONFIG`, som kan
   være en kolonsepareret liste der flettes, og ellers `~/.kube/config`.

   I `lab/k3s/bootstrap.sh` afsnit 3 kopieres
   `/etc/rancher/k3s/k3s.yaml` til `~/.kube/config` med `cp`, hvorefter filen
   får mode `600`. Kopien laves kun, hvis filen mangler eller afviger fra
   k3s-filen ifølge `cmp -s`. Resultatet er en ordret kopi af k3s' genererede
   kubeconfig:

   - Clusteren peger på `https://127.0.0.1:6443`, altså k3s' API-server på
     loopback, med k3s' CA-certifikat indlejret som
     `certificate-authority-data`.
   - Brugeren er et indlejret client-certifikat og en klientnøgle, ikke et
     token eller en ServiceAccount.
   - Contexten er k3s' standardcontext `default` med namespacet `default`.

   `docs/bevis/fase-0/kubeconfig.txt` bekræfter, at filen har mode
   `-rw-------`, ejes af `kristiannj`, og at `kubectl config view --minify`
   giver serveren `https://127.0.0.1:6443`.

   k3s skriver loopback som standard. Kubeconfigen virker derfor kun fra selve
   hosten og må ikke kopieres fra en anden maskine. Ekstern brug kræver både
   et passende TLS-SAN på API-serveren og en rettet server-URL.
   `--write-kubeconfig-mode 644` i bootstrap gør `/etc/rancher/k3s/k3s.yaml`
   læsbar for lokale brugere, så den ikke skal kopieres med sudo. Det er
   acceptabelt i dette enkeltbrugerlab, men ikke egnet til en delt maskine.

   `cp` er ikke en fletning: eventuelle andre klynger i `~/.kube/config` bliver
   overskrevet. Ved flere klynger kan man bruge `KUBECONFIG` med flere filer
   eller `kubectl config view --flatten`. k3s' admin-certifikat er medlem af
   `system:masters`, som RBAC ikke begrænser. Rollback flytter kun filen, hvis
   den stadig er byte-identisk med k3s-filen; med `--keep-k3s` røres den ikke.

   `kubectl config view` redigerer følsomme felter i outputtet, mens
   `--raw` viser dem. `--minify` viser kun den aktive context. Andre nyttige
   kommandoer er:

   ```bash
   kubectl config current-context
   kubectl config get-contexts
   kubectl config set-context --current --namespace=jenkins
   ```

   En Jenkins-controller uden for klyngen har brug for en kubeconfig eller et
   ServiceAccount-token for at starte agent-pods. En controller inde i
   klyngen bruger sin monterede ServiceAccount i stedet for en kubeconfig.
   Adgangen til API-serveren er derfor en credential på klienten, ikke en
   egenskab ved klyngen.

   Interviewformulering: "kubeconfig er klientens adressebog og nøglering:
   clusters, users og contexts, der parrer dem. k3s genererer en og lægger den
   i `/etc/rancher/k3s/k3s.yaml`, og bootstrap kopierer den til
   `~/.kube/config`. Den peger på `https://127.0.0.1:6443` med et indlejret
   admin-certifikat, og derfor er den host-lokal og skal genskabes, ikke
   kopieres, efter et maskinskifte."

3. Hvorfor er k3s et bedre valg end k3d på netop denne maskine?

   **Svar:** k3d er ikke et alternativ til k3s, men k3s pakket ind i
   Docker-containere: hver node er en container, og k3d bruger Docker-API'et til
   at oprette dem. Spørgsmålet er derfor, om k3s skal køre direkte på hosten
   eller inde i containere.

   Den afgørende grund på denne maskine er, at der ikke findes en
   Docker-daemon. `docker` er en podman-emulering uden daemon og uden
   `/var/run/docker.sock`. k3d har brug for den socket og fejler derfor, før
   klyngen kan oprettes. En podman-socket kan muligvis bruges i nogle setups,
   men især rootless drift kræver ekstra arbejde med cgroup-delegation og
   privilegier. Det ville gøre containerlaget til endnu et system, der skal
   vedligeholdes og fejlsøges.

   RAM er også en tung grund. Maskinen har 3,7 GiB i alt og havde cirka 1 GiB
   ledig ved kontroltidspunktet. En k3d-node lægger både en container-runtime
   og en node-container med sin egen containerd oven på hinanden. k3s direkte
   på hosten har én `k3s server`-proces, som indeholder apiserver, scheduler,
   controller-manager, kubelet og den indbyggede datastore. Det er den korteste
   vej og efterlader mest hukommelse til Jenkins og de øvrige workloads.

   Persistens taler også for k3s. Jenkins' PVC leveres af
   `local-path-provisioner` og ligger på hosten under
   `/var/lib/rancher/k3s/storage`. Den overlever genstarter og kan inspiceres
   og sikkerhedskopieres som almindelige filer. I en standard k3d-klynge ligger
   tilsvarende data i node-containerens filsystem, medmindre man eksplicit har
   konfigureret en volume. Sletter man k3d-klyngen, forsvinder Jenkins' historik,
   plugins og credentials med den.

   Netværket kræver også et ekstra lag i k3d. `bootstrap.sh --with-hosts` peger
   lab-navnene mod `127.0.0.1`, og k3s' Traefik kan binde hostens porte direkte.
   I k3d skal porte mappes eksplicit ved oprettelsen eller gennem k3d's
   nodekonfiguration. Afhængigt af k3d-versionen kan mappings også ændres
   senere, men det er stadig en ekstra indirektion sammenlignet med en
   host-installeret node.

   Endelig ligner k3s' fejlsøgning mere en rigtig node. Control plane og
   datastore kører som host-processer og optræder ikke i
   `kubectl get pods`. Man kan bruge `systemctl status k3s`,
   `journalctl -u k3s`, `/etc/rancher/k3s/` og `k3s crictl` direkte.

   k3d er stadig et godt værktøj til flere noder på én maskine, kasserbare
   klynger, versionsmatrixer og CI. Alle de fordele forudsætter dog en
   fungerende container-daemon og tilstrækkelig RAM. Det svar ville ændre sig,
   hvis maskinen fik en stabil Docker- eller podman-socket og rigeligt RAM.

   Interviewformulering: "k3d er k3s i Docker, hvor hver node er en container.
   Denne maskine har ingen Docker-daemon, så k3d har ingen socket at tale med.
   Dertil er RAM den bindende begrænsning, og k3d lægger to lag ind under
   klyngen. k3s er én binær som systemd-tjeneste med indbygget containerd:
   færre afhængigheder, PVC'en på rigtig disk og en fejlsøgning, der ligner en
   rigtig node."

## Læs om det

- k3s: <https://docs.k3s.io/>
- Kubernetes-grundbegreber: <https://kubernetes.io/docs/tutorials/kubernetes-basics/>
- Jenkins-handbogen (baggrund for resten): <https://www.jenkins.io/doc/book/>
