# Arkitektur

Kort notatbog om, hvordan laboratoriets k3s-klynge hænger sammen. Dokumentet
beskriver den aktuelle arkitektur og de komponenter, som senere faser bygger
oven på. Uddybende forklaringer ligger i [`docs/teori/`](teori/index.md),
konkrete opgaver i [`docs/howto/`](howto/index.md), fejlfinding i
[`docs/runbooks/`](runbooks/index.md), og præcise fakta i
[`docs/reference/`](reference/index.md).

## Målarkitektur

```
                 ┌──────────────────────────── k3s (enkelt node) ─────────────────────────────┐
                 │                                                                            │
  git push ─────►│  Gitea ──webhook──► Jenkins controller (Helm + JCasC)                       │
  (in-cluster)   │                          │                                                  │
                 │                          ├─ kubernetes-plugin ──► Jenkins agent-pods        │
                 │                          │        (ephemære)      ├─ build image (Kaniko)   │
                 │                          │                         └─ kør tests (JUnit)    │
                 │                          ├─ SonarQube / lint ──► quality gate               │
                 │                          ├─ privat registry / Nexus                        │
                 │                          └─ Vault ──► hemmeligheder til pipelines            │
                 │                                                                            │
                 │  Ingress: jenkins.lab.local · gitea.lab.local · vault.lab.local             │
                 └────────────────────────────────────────────────────────────────────────────┘
```

Fase 1 bygger kun kassen i midten — Jenkins controlleren. Resten kommer i de
senere faser; se fase-tabellen i `PLAN.md`.

## Arkitekturvalg

De varige valg og deres konsekvenser er dokumenteret som ADR'er:

- [ADR 0002 – k3s direkte på hosten](beslutninger/0002-k3s-direkte-paa-hosten.md)
- [ADR 0003 – Helm deployment og JCasC-konfiguration adskilt](beslutninger/0003-helm-og-jcasc-adskilt.md)
- [ADR 0004 – chart, controller- og agent-images pinnes](beslutninger/0004-pin-chart-og-images.md)

## Mappestruktur

```
.
├── PLAN.md               # kort overblik: mål, status, fase-tabel, krav, rollback
├── AGENTS.md             # instruktioner til coding agents
├── README.md
├── .gitignore
├── docs/
│   ├── arkitektur.md     # dette dokument
│   ├── historik/         # logbog og historiske kørsler
│   ├── beslutninger/     # ADR'er for varige valg
│   ├── laerebog/         # aktiv læringssti med faseoversigter og trinsider
│   ├── teori/            # emneopdelt forklaring og arkitektur
│   ├── howto/            # målrettede og genbrugelige opgaveinstruktioner
│   ├── runbooks/         # symptomdrevne diagnose- og recoveryprocedurer
│   ├── reference/        # versioner, navne, stier og endepunkter
│   ├── faser/            # kompatibilitetsstier for flyttede faseark
│   ├── referencer/       # kompatibilitetsstier for flyttede artikler
│   └── bevis/            # fase-N/ med logs, renderede manifester, skærmbilleder
├── lab/
│   ├── lib/common.sh     # delte hjælpefunktioner til alle lab-scripts
│   ├── k3s/              # bootstrap.sh + rollback.sh
│   └── jenkins/          # rollback.sh for Jenkins-deploymentet
├── jenkins/
│   ├── helm-values.yaml  # deployment-laget (Helm)
│   └── casc/jenkins.yaml # konfigurations-laget (JCasC)
├── pipelines/            # Jenkinsfiles pr. eksempelapp (Fase 2)
├── shared-library/       # Groovy shared library (Fase 2)
├── apps/                 # små eksempelapps som byggetarget (Fase 2)
└── tests/                # JenkinsPipelineUnit-tests (Fase 2)
```

`Opslag` og `2026-09-22_ufst-2-jenkins.toml` er versioneret som projektets
faglige og erfaringsmæssige udgangspunkt. Begge dokumenter er offentligt
tilgængelige, og ingen af dem indeholder hemmeligheder.

## Noder og control plane i k3s

> **Maskinskifte:** Node-outputtet og kapacitetstallene nedenfor er et snapshot
> fra den oprindelige laptop. Erstatningsmaskinen skal bootstrappes forfra, og
> eksemplerne skal opdateres med `kubectl get nodes -o wide` efter den nye
> klynge er klar.

**En node er en maskine.** En Kubernetes-klynge består af en control plane, der
træffer beslutninger, og et antal noder, der udfører arbejdet. En pod bliver
altid placeret *på* en node — aldrig i tomme luft. Enkelt sagt: control plane er
hjernen, noderne er musklerne.

**I dette laboratorium er der præcis én node: denne maskine.** k3s er en
lettilgængelig distribution, hvor den samme maskine både kan være control plane
og worker, og det er derfor, node-kolonnen `ROLES` viser `control-plane`. Ved en
større opsætning ville man have separate control-plane-noder og worker-noder.

### Hvor komponenterne faktisk kører

| Komponent | Hvor | Kan ses med |
| --- | --- | --- |
| kube-apiserver, scheduler, controller-manager, datastore | Inde i processen `/usr/local/bin/k3s server` | `ps -ef \| grep '[k]3s server'` |
| kubelet | Samme proces (port 10250) | `ss -ltnp` |
| containerd | Indbygget i k3s, ikke systemd-unit'en `containerd` | `containerd-shim`-processer under `/var/lib/rancher/k3s/data/…` |
| coredns, traefik, metrics-server, local-path-provisioner | Rigtige pods i `kube-system` | `kubectl get pods -n kube-system` |
| Jenkins, Gitea, Vault … | Pods i deres egne namespaces (senere faser) | `kubectl get pods -A` |

Datastoren er ikke nødvendigvis etcd: en standard k3s-installation bruger SQLite
via kine (`/var/lib/rancher/k3s/server/db/state.db`), og embedded etcd bruges
kun, hvis serveren blev startet med `--cluster-init`. Det er samme fil, som
secrets ender i — se "Secrets: nu og i produktion" nedenfor.

Dette er den centrale forskel fra kind, minikube og Docker Desktop: der kører
control plane som containere, man kan se i `docker ps`. k3s kompilerer hele
control plane ind i én binær og kører den som host-processer, så den optræder
**aldrig** i `kubectl get pods`.

### Node-objektet i API'et

Noden findes også som et objekt i Kubernetes, og det er den registrering,
`kubectl get nodes` læser. Det aktuelle snapshot fra erstatningsmaskinen er
kontrolleret 2026-12-04:

| Felt | Aktuel værdi |
| --- | --- |
| Navn | `kristian-80xr` |
| Status og rolle | `Ready`, `control-plane` |
| Kubernetes | `v1.37.3+k3s1` |
| Intern IP | `192.168.0.165` |
| OS og kernel | Debian GNU/Linux 13 `trixie`, `6.12.118+deb13-amd64` |
| Container-runtime | `containerd://2.3.7-k3s1` |

Hostens samlede RAM er cirka 3,7 GiB. Det er mindre end den oprindelige maskines
7 GiB og er grunden til, at laboratoriet sætter eksplicitte CPU- og
hukommelsesgrænser på Jenkins og agent-pods.

- **Capacity / Allocatable** er nodens resurser og de tal, scheduleren lægger
  pods ind i forhold til. Brug `kubectl describe node` for de aktuelle værdier.
- **Labels** er hvordan man vælger noder. `kubernetes.io/hostname` er unik, og
  `node-role.kubernetes.io/control-plane` fortæller, at maskinen også er
  control plane. En `nodeSelector` i et pod-manifest matcher disse labels.
- **PodCIDR** er det subnet, noden uddeler pod-IP'er fra. Beviset viser
  pod-IP'er i `10.42.0.0/24`.
- **STATUS `Ready`** betyder, at kubelet melder, at noden er sund og kan tage
  imod nye pods. Er den `NotReady`, bliver der ikke planlagt nye pods.

### Fra en node til flere

Vil man have flere noder, installerer man k3s på endnu en maskine og peger den
mod den første. Så får man to `Ready`-linjer i `kubectl get nodes`, og
control plane og workers kan skilles ad. Det er den vej, opslaget kalder
"Rancher Kubernetes", og den hører til Fase 9 i `PLAN.md`.

### Sådan tjekker du det selv

```bash
kubectl get nodes -o wide             # node-listen
kubectl describe node                 # kapacitet, labels, pods, events
kubectl get pods -A -o wide           # NODE-kolonnen viser, hvor hver pod kører
ps -ef | grep '[k]3s server'          # control plane som host-proces
ss -ltnp | grep 6443                  # apiserver-lytteren
```

### Historisk snapshot fra den oprindelige maskine

Følgende var gældende før maskinskiftet. Tallene og navnene er bevaret som
historik og må ikke læses som aktuelle maskinfakta:

```text
Name:                kristian-vivobook-go-e1504fa-e1504fa
Roles:               control-plane
Capacity/Allocatable: cpu 8 · memory 7378844Ki (~7 GiB) · pods 110 · ephemeral-storage ~486 GiB
Labels:              kubernetes.io/hostname, kubernetes.io/os=linux, kubernetes.io/arch=amd64,
                     node-role.kubernetes.io/control-plane=true, node.kubernetes.io/instance-type=k3s
Annotation:          alpha.kubernetes.io/provided-node-ip = 192.168.0.133
Kubelet Version:     v1.36.5+k3s1
Container Runtime:   containerd://2.3.4-k3s1.36
PodCIDR:             10.42.0.0/24
```

## Java: tre runtimes, tre steder

Java optræder tre steder i laboratoriet, og de har intet med hinanden at gøre.
Det er værd at holde fast, fordi navnet "jdk21" går igen i alle tre, men
betyder noget forskelligt.

| Runtime | Hvor den ligger | Hvem bestemmer versionen | Hvad den bruges til |
| --- | --- | --- | --- |
| Maskinens Java (apt) | `/usr/lib/jvm/java-21-openjdk-amd64` | dig, med `apt install` | kun værktøjer, *du* kører lokalt: `mvn test` på `tests/`, Groovy-scripts |
| Controllerens Java | bagt ind i `jenkins/jenkins`-imaget | `controller.image.tag` i `jenkins/helm-values.yaml` | at køre Jenkins selv (WAR-filen) |
| Agent-poddenes Java | bagt ind i `jenkins/inbound-agent`-imaget | imagetaggen i `jenkins/casc/jenkins.yaml` | at køre dine builds — altså den JDK, `apps/`-eksempelappen kompileres med i Fase 3 |

De to sidste kører inde i containere og er derfor upåvirket af, hvad der er
installeret på maskinen. Containeren har sin egen Java med, fordi imaget er
bygget med den: `jenkins/jenkins` har den under `/opt/java/openjdk`, og
agent-imaget har Java med i selve imaget, hvor tag-suffikset (`-jdk21`) vælger
hvilken. Et build skal kunne *kompilere*, så agenten skal have en JDK-variant —
en ren JRE ville kun kunne afvikle.

Det giver to praktiske konsekvenser:

- **At skifte Java på maskinen ændrer ikke, hvad Jenkins kører på.** Og omvendt:
  at pinne controlleren til Java 21 stiller ingen krav til maskinens Java. Det er
  derfor, "jdk21" i anbefalingen om en fast image-tag er et *container*-valg —
  ikke et krav fra denne maskine. Det er stadig et godt valg, fordi det matcher
  agent-imaget og den Java-version, du selv kan teste med lokalt.
- **Maskinens Java er kun relevant for det, du kører udenfor klyngen.** Den er
  i øjeblikket kun en JRE (`openjdk-21-jre`), altså nok til at *afvikle* Java,
  men den kan ikke *kompilere* noget — der er ingen `javac`. Fase 2's
  `mvn -f tests/pom.xml test` kræver derfor først:

  ```bash
  sudo apt install openjdk-21-jdk-headless maven   # kræver net og root
  ```

  k3s, containerd, `kubectl` og `helm` er alle binære filer og bruger ingen Java.

### Sådan tjekker du det selv

```bash
java -version                        # maskinens runtime (JRE)
command -v javac                     # tom = ingen compiler på maskinen
dpkg -l 'openjdk*' | awk '/^ii/{print $2}'   # hvilke pakker der er installeret
kubectl exec -n jenkins jenkins-0 -c jenkins -- java -version   # containerens Java
```

## Secrets: nu og i produktion

`jenkins-admin` fra Fase 1 trin 2 er oprettet med `kubectl create secret generic`
og ligger som et Secret-objekt i namespacet `jenkins`. Det er det mønster
chartet selv anbefaler (`existingSecret`), og det løser det vigtigste: værdien
står hverken i git eller i JCasC-YAML'en.

### Hvad der sker med værdien

| Trin | Hvad |
| --- | --- |
| Lagring | Base64 i Secret-objektet og dermed læsbart i k3s' datastore på disken. Base64 er kodning, ikke kryptering, og `--secrets-encryption` er ikke slået til som standard |
| Adgang via API'et | RBAC. `rbac.readSecrets: false` betyder, at Jenkins' egen service account **ikke** må læse secrets — men husk, at den, der må oprette pods i namespacet, kan montere dem |
| Vej ind i Jenkins | Chartet projicerer Secret'en som filer under `/run/secrets/additional`, miljøvariablen `SECRETS` peger på mappen, og JCasC læser `${chart-admin-password}` derfra |
| Revisionsspor | Ingen. Man kan se *at* nogen læste objektet, ikke hvem der brugte værdien til hvad |

### Hullerne, og hvad produktion gør i stedet

| Hvad mangler | Produktionssvar |
| --- | --- |
| Identitet | SSO mod en IdP (OIDC/SAML) til mennesker, plus en `break-glass`-konto på lokal auth, hvis credential ligger i en secret-store |
| Kilde til sandhed | En secret-manager (Vault KV) frem for en manuel `kubectl`-kommando — med audit-log over hvem der læste hvad |
| Vej ind i klyngen | External Secrets Operator: en `ExternalSecret` i git synkroniserer Vault → Kubernetes-Secret. Alternativt Vault Agent Injector/CSI, hvor værdien injectes i podden og aldrig bliver et Kubernetes-objekt |
| Kryptering i hvile | k3s startet med `--secrets-encryption`, eller KMS hos en managed udbyder. Anden linje, ikke en erstatning |
| Rotation | Ny værdi i Vault → sync → JCasC-reload via `config-reload`-sidecar'en, så rotation bliver en pipeline-opgave frem for et klik i UI'et |
| Job-credentials | Kortlivede credentials fra Vault via Vault-pluginnet i stedet for statiske tokens i Jenkins' eget credential-store |

Uden Vault findes mellemvejen SOPS+age eller Sealed Secrets: værdien ligger
krypteret i git og kan kun dekrypteres i klyngen. Bedre end en rå Secret, men
svagere på rotation og revision.

### Hvorfor det er en fase og ikke en eftertanke

Fase 1's trin 7 beder om bevis for, at miljøet kan genopstå fra git alene.
`rollback.sh --delete-data` sletter namespacet og dermed også Secret'en, så
genopbygningen kræver, at trin 2 køres igen — med et nyt password. Kravet er
altså sandt for alt undtagen credentials.

Med Vault som kilde og en `ExternalSecret` i git genskaber klyngen selv
credential'en efter en wipe, uden at Jenkins-chartet eller `existingSecret`
ændrer sig. Det er derfor, Fase 6 er den fase, der gør definition-of-done-kravet
sandt i sin fulde form.

### Sådan tjekker du det selv

```bash
ps -ef | grep '[k]3s server'                                 # led efter --secrets-encryption
ls /var/lib/rancher/k3s/server/db/                           # datastore-filen
ls /var/lib/rancher/k3s/server/cred/encryption-config.json   # findes kun hvis kryptering er slået til
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}'   # nøgler, ikke værdier
```
