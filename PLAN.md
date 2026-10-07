# Plan – Jenkins & Kubernetes-laboratorium (UFST JaaS / SRE)

> **Formål:** genopbygge og dokumentere praktiske Jenkins-kompetencer
> (pipelines, JCasC, drifts­fejl­finding) i et lille, realistisk k3s-baseret
> "JaaS"-setup, så du kan gå til samtale med konkrete beviser – ikke kun
> CV-linjer.
>
> **Kilder:** jobopslaget i [`Opslag`](Opslag) og CV'et i
> [`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml).

---

## Sådan bruger du planen

Hver fase har fire faste dele. De betyder noget bestemt:

- **Mål** – hvad der skal virke, når fasen er slut.
- **Opgaver** – de konkrete handlinger, der fører derhen.
- **Bevis** – den *kørsel eller det output*, der viser, at fasen virkelig
  virker. Det er kernen i det hele: **konfiguration er ikke bevis i sig selv.**
  `helm-values.yaml` og `jenkins.yaml` er *input*-filer; beviset er den kørsel,
  hvor Jenkins faktisk starter ud fra dem. I Fase 0 er scriptet derfor heller
  ikke beviset – beviset er outputtet fra `kubectl get nodes` efter du kørte det.
  Beviset lægges som filer under `docs/bevis/fase-N/` (log-udskrifter, renderede
  manifester, skærmbilleder) og beskrives i fasens ark.
- **Selvtest** – et par spørgsmål, du skal kunne svare på *med egne ord*, uden
  først at slå op. Det er ikke en eksamen eller en gate; det er aktiv
  genkaldelse, og det er præcis den slags spørgsmål, der kommer i en samtale.
  Svarer du forkert, er det bare et signal om, hvad du skal læse om.

Du "kører" ikke YAML-filerne direkte. Helm oversætter `helm-values.yaml` til
Kubernetes-ressourcer, og JCasC-pluginnet læser `jenkins.yaml`, når Jenkins
starter. Det er selve kørslen, du fanger som bevis.

Hvert fase-ark ligger i `docs/faser/fase-N.md`. Det er der, du skriver
selvtest-svarene, noterer hvilket bevis du lagde hvor, og krydser opgaver af.
`docs/logbog.md` er kun til korte, daterede noter undervejs.

---

## Rollback pr. fase

En fase er ikke færdig, før den kan rulles tilbage. Det er den samme
"You build it, you run it"-tanke: man skal kunne fortryde et deploy.
Konventionen er:

- Hver fase har et rollback-script i `lab/<komponent>/rollback.sh`, som fjerner
  præcis det, fasens bootstrap eller install lagde op.
- Scriptet er **destruktivt med bremser**: det skriver hvad der sker, kræver
  bekræftelse, og har `--dry-run` til at se handlingerne uden at udføre dem.
  `--yes` springer bekræftelsen over (til automatisering).
- Delte hjælpefunktioner (`log`, `warn`, `confirm`, `run` …) ligger i
  `lab/lib/common.sh`, så alle scripts opfører sig ens.
- Rollback af en ren kode-fase (fx pipelines) er et `git revert` – ikke et script.

| Fase | Rollback | Data der går tabt |
| --- | --- | --- |
| 0 | `lab/k3s/rollback.sh` | Hele k3s-klyngen (intet af værdi endnu) |
| 1 | `lab/jenkins/rollback.sh` | Jenkins-hjem – kun med `--delete-data` |
| 2 | `git revert` / slet Jenkinsfile | Ingen |
| 3 | slet registry-indhold / namespace | Container-images |
| 4 | `helm uninstall gitea -n gitea` | Git-repos |
| 5 | `helm uninstall sonarqube nexus` | Analyse- og artefakthistorik |
| 6 | `helm uninstall vault -n vault` | Secrets |
| 7 | fjern monitoring-releases | Metrics-historik |
| 8 | ingen (kun dokumentation) | – |

---

## 0. Kort anbefaling

1. **Kør Jenkins i k3s på denne maskine** – ikke i Docker Desktop. k3s er
   batteri-inkluderet (containerd, Traefik-ingress, `local-path`-storage) og
   passer til en enkelt maskine, hvor der ikke findes en Docker-daemon.
2. **Byg laboratoriet som "JaaS i det små".** Samme byggeklodser som i en
   rigtig JaaS-platform: Helm + JCasC + shared libraries + dynamiske
   Kubernetes-agenter + private registry. Det er præcis den arkitektur, opslaget
   beskriver.
3. **Læg fejlfinding ind fra dag ét.** Rollen er SRE-præget ("You build it, you
   run it"). Derfor er hver fase bygget med små, planlagte nedbrud ("game
   days"), så du øver triage – ikke kun den glade vej.
4. **Front-load JCasC og pipelines.** Det er opslagets to tungeste
   kernekompetencer, og de er også dem, du lettest kan demonstrere til en
   samtale.
5. **Versionér alt og skriv korte noter undervejs.** Saml beviserne i issues i
   git, så projektet både er et læringsforløb og et porteføljestykke.

Samtalerne i opslaget afholdes **løbende**, og ansættelsen starter 1. december
2026. Læg derfor faserne, så Fase 0–2 (miljø, JCasC, pipelines) er på plads
først – de er det stærkeste samtalestof.

---

## 1. Hvorfor k3s på netop denne maskine

| Mulighed | Vurdering |
| --- | --- |
| **k3s (anbefalet)** | Én installation, ingen ekstern runtime, lavt footprint. Bundler containerd, Traefik og `local-path`-provisioner. Passer til 7 GB RAM. |
| k3d / kind | Kræver en container-runtime (Docker/Podman) som vært. Her er `docker` blot podman-emuleret uden daemon, så det bliver et ekstra, skrøbeligt lag. |
| MicroK8s / kubeadm | Fin Kubernetes, men mere tung og mere "cluster-agtig", end en enkeltmaskine har brug for. |
| Docker Compose + Jenkins | Dækker ikke Kubernetes-kravet i opslaget og giver ikke pod-agenter. |

**Vigtigt om image-builds:** der er ingen Docker-daemon på maskinen (`docker`
er en podman-emulator). Brug derfor **Kaniko**, **BuildKit rootless** eller
`podman` inde i en Jenkins-agent-pod til at bygge images – det er samtidig
tættere på, hvordan man bygger images i et rigtigt Kubernetes-miljø.

**Ressourcer:** maskinen har 7 GB RAM og ~1,8 GB ledigt lige nu. Sæt derfor
eksplicitte CPU-/hukommelses-grænser på Jenkins og på agent-pods, og undlad at
installere tunge komponenter (fx Artifactory OSS) oveni hinanden. Planen
lægger de tunge ting i separate, valgfrie faser.

---

## 2. Maskinens tilstand (verificeret 2026-10-02)

| Ressource | Fundet | Betydning for planen |
| --- | --- | --- |
| OS | Linux Mint 22.3 (Ubuntu 24.04-base) | `apt`-pakker og de officielle install-scripts virker direkte. |
| Kernel | 7.1.12 | Moderne; k3s og containerd kan køre uden særlige moduler. |
| CPU | 8 kerner, AMD-v (`svm`) | Rigt i forhold til formålet; kan også køre en lokal VM senere. |
| RAM | 7,0 GiB total, ~1,8 GiB ledigt | **Dimensionér med grænser.** Luk tunge apps under builds. |
| Disk | 338 GB ledigt på `/` | Plads nok til images, PV'er og et lokalt registry. |
| `kubectl` | v1.37 | Klar til at pege på k3s-konteksten. |
| Java | OpenJDK 21 | Jenkins 2.4xx understøtter Java 17/21 – fint til controller. |
| Python | 3.12 | Klar til automatiseringsscripts. |
| `docker` | podman-emuleret, **ingen daemon** | Byg images med kaniko/buildkit i pods. |
| Mangler | `k3s`, `helm`, `groovy`, `maven`, `jq`, `yq` | Installeres i Fase 0 (Groovy/Maven kan i stedet køres i agent-pods). |
| Git | Ingen historik; `.git` er en tom stub | Første skridt i Fase 0 er at initialisere repoet. |

---

## 3. Målarkitektur

```
                 ┌──────────────────────────── k3s (enkelt node) ─────────────────────────────┐
                 │                                                                            │
  git push ─────►│  Gitea ──webhook──► Jenkins controller (Helm + JCasC)                       │
  (in-cluster)   │                          │                                                  │
                 │                          ├─ kubernetes-plugin ──► Jenkins agent-pods        │
                 │                          │        (ephemerale)     ├─ build image (Kaniko)  │
                 │                          │                         └─ kør tests (JUnit)    │
                 │                          ├─ SonarQube / lint ──► quality gate               │
                 │                          ├─ privat registry / Nexus                        │
                 │                          └─ Vault ──► hemmeligheder til pipelines            │
                 │                                                                            │
                 │  Ingress: jenkins.lab.local · gitea.lab.local · vault.lab.local             │
                 └────────────────────────────────────────────────────────────────────────────┘
```

Komponenter og hvorfor de er med:

- **Jenkins controller** (Helm) – selve JaaS-motoren; konfigureres 100 % fra
  JCasC-YAML i git.
- **Kubernetes-plugin + agent-pods** – matcher kravet om "Jenkins Kubernetes
  deployments" og giver isolerede, kortlivede builds.
- **Gitea** – letvægts GitHub-erstatning lokalt, så webhooks og API-integration
  kan øves uden at forstyrre eksterne repos. Den rigtige GitHub-integration
  øves samtidig mod et rigtigt repo.
- **SonarQube (eller lint-fallback)** – kvalitetsgate, som nævnes eksplicit i
  opslaget.
- **Privat registry / Nexus** – Artifactory-rollen i laboratoriet (Artifactory
  OSS er tungt; Nexus eller `registry:2` er lettere og dækker det samme mønster).
- **Vault** – øver sikker håndtering af secrets og adgangsstyring.

> **DNS lokalt:** tilføj `*.lab.local`-navne i `/etc/hosts` (eller brug
> `nip.io`), pegende på k3s-nodens IP, så ingress-navnene virker.

---

## 4. Mappestruktur

```
.
├── AGENTS.md              # instruktioner til coding agents
├── PLAN.md                # denne plan
├── README.md
├── Opslag                # jobopslaget (kilde)
├── 2026-09-22_ufst-2-jenkins.toml
├── .gitignore
├── docs/
│   ├── arkitektur.md      # arkitektur og beslutninger (ADR-agtigt)
│   ├── runbooks/          # fejlfindingstrin pr. scenarie (game days)
│   └── logbog.md          # korte, daterede noter om hvad du lærte
├── lab/
│   ├── k3s/bootstrap.sh   # idempotent opsætning: k3s, helm, kubeconfig
│   ├── registries/        # lokalt registry / Nexus
│   ├── gitea/             # Gitea Helm values
│   ├── vault/             # Vault Helm values
│   └── sonarqube/         # SonarQube Helm values (Fase 5)
├── jenkins/
│   ├── helm-values.yaml   # chart-values (ressourcegrænser, plugins, ingress)
│   └── casc/jenkins.yaml  # JCasC: globale settings, credentials, agents
├── pipelines/             # Jenkinsfiles pr. eksempelapp
├── shared-library/        # Groovy shared library (vars/ og src/)
├── apps/                  # små eksempelapps til at bygge (Java, Python)
└── tests/                 # JenkinsPipelineUnit-tests af shared library
```

---

## 5. Faserne

### Fase-oversigt

| Fase | Uge | Tema | Krav fra opslaget | Bevis |
| --- | --- | --- | --- | --- |
| 0 | – | Miljø, git og grundlag | Basisfærdigheder, Bash, Linux | `bootstrap.sh`, grøn `kubectl get nodes` |
| 1 | 1 | Jenkins på k3s med JCasC | Jenkins-arkitektur, JCasC | `jenkins/casc/jenkins.yaml`, Helm-values |
| 2 | 2 | Pipelines og shared libraries | Groovy, pipelines, automatiserede test-jobs | `pipelines/`, `shared-library/`, `tests/` |
| 3 | 3 | Kubernetes-agenter og container-images | Kubernetes, Docker, Java | Agent-pod-template, bygget og pushet image |
| 4 | 4 | Git & GitHub-integration | Git/GitHub, webhooks, API | Multibranch-job, webhook-trigget build |
| 5 | 5 | Kvalitet og artefakter | Artifactory, SonarQube | Quality gate + artefakt i registry |
| 6 | 6 | Secrets og adgangsstyring | Vault, sikkerhed | Vault-integration, RBAC-manifest |
| 7 | 7 | Drift, overvågning, fejlfinding | Fejlfinding, optimering af deployment | Runbooks + gennemførte game days |
| 8 | 8 | Portefølje og interviewedemo | Formidling, samlet profil | Arkitektur­dokument, demo-script |
| 9 | valgfri | Rancher + VM-drift (vSphere-agtigt) | Rancher, Linux VM-drift | Rancher-UI, lokal VM |

### Fase 0 – Miljø, git og grundlag (1–2 dage)

**Mål:** et fungerende k3s-miljø og et git-repo, der kan rumme resten.

**Opgaver**

- `git init` (fjern den tomme `.git`-stub, hvis git brokker sig), opret
  `.gitignore` (`values-secrets.yaml`, `*.kubeconfig`, `*.env`).
- Installér **k3s** (`curl -sfL https://get.k3s.io | sh -`) og **helm**.
- Kopiér `/etc/rancher/k3s/k3s.yaml` til `~/.kube/config`, og bekræft med
  `kubectl get nodes` og `kubectl get pods -A`.
- Opret namespaces: `jenkins`, `gitea`, `registry`, `vault`, `monitoring`.
- Streng terrænet op: sæt `PriorityClass`/`ResourceQuota` pr. namespace, så et
  løbsk build ikke tager hele maskinen.
- Repetér det grundlæggende: `git`-workflow, `kubectl`-kommandoer, Bash.

**Bevis:** `lab/k3s/bootstrap.sh` (idempotent), `docs/logbog.md` med
første post.

**Selvtest:** Kan du forklare forskellen på containerd og Docker, og hvorfor
k3s ikke har brug for en Docker-daemon?

### Fase 1 – Jenkins på k3s med JCasC (uge 1)

**Mål:** en Jenkins-controller, der kan genopstå fra git alene.

**Opgaver**

- Installér det officielle `jenkins/jenkins`-chart med egne values: ingress,
  persistence (den indbyggede `local-path`-provisioner), ressourcegrænser.
- Aktiver **JCasC** (`controller.JCasC`) og læg hele konfigurationen i
  `jenkins/casc/jenkins.yaml`: antal executorer, URL, systembeskeder, globale
  credentials (via miljøvariabler/secret-referencer), agent-cloud.
- Pin plugin-listen i values, så opsætningen er reproducerbar.
- Øv **Jenkins-arkitektur**: controller vs. agent, remoting/JNLP, executors,
  `JENKINS_HOME`-layout.
- Test "genopstå fra nul": slet releasen, geninstallér fra git, verificér at
  konfigurationen er identisk.

**Bevis:** `jenkins/helm-values.yaml`, `jenkins/casc/jenkins.yaml`, notat om
arkitekturen i `docs/arkitektur.md`.

**Selvtest:** Hvilke dele af Jenkins kan du konfigurere i JCasC, og hvad kan
du *ikke*? Hvad sker der, hvis JCasC-YAML'en er ugyldig?

### Fase 2 – Pipelines og shared libraries (uge 2)

**Mål:** pipelines som kode og en delt Groovy-library med tests.

**Opgaver**

- Skriv en **declarative pipeline** til en lille eksempelapp i `apps/`.
- Udtræk fælles logik til en **shared library** (`vars/` + `src/`), fx
  `buildAndTest()`, `publishImage()`, `qualityGate()`.
- Tilføj **JenkinsPipelineUnit**-tests under `tests/` og kør dem i CI.
- Øv fejlfinding på pipelines: manglende credentials, forkert `agent`-blok,
  Groovy-sandbox-fejl, "den virkede i går".
- Byg en lille **Python**-helper (fx release-noter eller versionsstempling), så
  Python-kravet også bliver berørt.

**Bevis:** `pipelines/*.Jenkinsfile`, `shared-library/`, `tests/`, grønne tests.

**Selvtest:** Hvad er forskellen på declarative og scripted pipeline? Hvordan
versionerer og frigiver man en shared library?

### Fase 3 – Kubernetes-agenter og container-images (uge 3)

**Mål:** builds der kører i kortlivede pods, og images der bygges uden Docker.

**Opgaver**

- Konfigurér **kubernetes-plugin** med pod-templates: en Java/Maven-agent-pod og
  en generisk shell-pod, med ressourcegrænser og `serviceAccount`.
- Byg et **container-image med Kaniko** (eller BuildKit rootless) og push til
  det lokale registry.
- Kør en Java-eksempelapp (byg + test) som bevis på JVM/JDK-erfaring.
- Bevis isolering: to samtidige builds skal ikke kunne se hinandens filer.

**Bevis:** pod-template i `jenkins/casc/` eller values, `pipelines/build-image.Jenkinsfile`.

**Selvtest:** Hvad sker der med en agent-pod, der bliver `OOMKilled` midt i et
build? Hvordan finder du ud af det?

### Fase 4 – Git & GitHub-integration (uge 4)

**Mål:** webhook-triggerede, multibranch-baserede builds.

**Opgaver**

- Opret **Gitea** i klyngen, push et repo dertil, opsæt **webhook** til Jenkins.
- Opret et **Multibranch Pipeline**-job, der automatisk bygger nye branches og
  pull requests.
- Øv **GitHub-app/token og API**: branch protection, status checks, PR-builds.
- Øv "opsætning og rettelse af jobs": importér et eksisterende Jenkinsfile, der
  er gået i stykker, og få det grønt igen.

**Bevis:** Gitea-values, webhook-konfiguration, multibranch-job, skærmbilleder
eller logudsnit i `docs/`.

**Selvtest:** Hvad er forskellen på en webhook og polling? Hvordan fejlfinder
du en webhook, der ikke udløser et build?

### Fase 5 – Kvalitet og artefakter (uge 5)

**Mål:** kvalitetsgates og artefakt-håndtering som i opslaget.

**Opgaver**

- Sæt **SonarQube** op (eller et lettere lint-alternativ, hvis RAM er stram), og
  lad pipelinen fejle på en kvalitetsgate.
- Sæt et **artefakt-lager** op (Nexus eller det lokale registry) og publicér
  build-artefakter.
- Tilføj **automatiserede test-jobs**: unit-tests, rapport-indsamling (JUnit) og
  trend.

**Bevis:** pipeline med kvalitetsgate, artefakt hentet fra registry.

**Selvtest:** Hvordan håndterer du en flaky test, der blokerer en release?

### Fase 6 – Secrets og adgangsstyring (uge 6)

**Mål:** hemmeligheder ude af pipelines og ind i en vault.

**Opgaver**

- Sæt **HashiCorp Vault** op i klyngen (dev-mode er fint til læring).
- Integrér via Jenkins' Vault-plugin: hent secrets ved build-tid frem for at
  gemme dem i Jenkins-credentials.
- Stram **RBAC**: dedikerede service accounts pr. namespace, least privilege.
- Tilføj **image-scanning** (fx Trivy) som gate i pipelinen.
- Repetér, hvordan man aldrig committer secrets (git-hooks/secret-scanning).

**Bevis:** Vault-values, JCasC-credentialbinding, RBAC-manifest, scan-rapport.

**Selvtest:** Hvad er forskellen på "secrets i Jenkins" og "secrets i Vault",
og hvornår vil du bruge hvad?

### Fase 7 – Drift, overvågning og fejlfinding (uge 7)

**Mål:** kunne triage en platform i drift – kernen i SRE-rollen.

**Opgaver**

- Sæt letvægtsovervågning op (Prometheus + Grafana + Loki, eller k3s' indbyggede
  metrics + `kubectl`-triage).
- Lav **alarmer** på de vigtigste tilstande: agent-pod uden hukommelse, node
  `NotReady`, PVC næsten fuld, controller-respons-tid.
- Skriv **runbooks** i `docs/runbooks/` for de scenarier, opslaget nævner.

**Bevis:** runbooks + gennemførte game days (se afsnit 6).

**Selvtest:** Gå en game day igennem fra symptom til root cause uden at slå op
først.

### Fase 8 – Portefølje og interviewedemo (uge 8)

**Mål:** kunne fremvise og forklare projektet på 10 minutter.

**Opgaver**

- Skriv `docs/arkitektur.md` færdig: diagram, beslutninger og trade-offs.
- Lav et kort demo-script: "her er JCasC", "her fejler et build, se hvordan jeg
  fejlfinder", "her er en genopbygning fra git".
- Map hver fase til de CV-punkter og opslags-krav, den dækker.
- Repetér en forklaring på arbejdsmarkeds­pausen, der lander på, hvad du har
  bygget siden – projektet her er svaret.

**Bevis:** `docs/arkitektur.md` + demo-script + kort videogennemgang (valgfrit).

### Fase 9 (valgfri) – Rancher og VM-drift

**Mål:** ramme opslagets "Rancher Kubernetes" og "Linux virtuelle maskiner
(gerne vSphere)".

**Opgaver**

- Installér **Rancher** på k3s (eller tilkobl en ekstra node) og øv
  cluster-administration.
- Rejs en lokal **VM** (libvirt/QEMU – maskinen har AMD-v) og øv drift og
  fejlfinding af en Linux-server, som den ville se ud på vSphere.
- Skriv ned, hvordan du ville migrere tilsvarende arbejdsgange til en
  vSphere/Azure-kontekst.

---

## 6. Fejlsøgningsøvelser (game days)

Øv disse med vilje – én ad gangen, og skriv en runbook bagefter. Det er her,
SRE-delen af rollen bliver konkret.

| Scenario | Provokeres ved | Øv dette |
| --- | --- | --- |
| Agent-pod `OOMKilled` | Sæt lav memory-limit på en agent-pod | `kubectl describe`, events, Jenkins-buildlog, justér limits |
| Node `NotReady` | Stop k3s-servicen / fyld disken | Triage-rækkefølge, `kubectl get events`, genstart |
| PVC fuld | Skriv store filer i et volumen | Find forbrugeren, ryd op, sæt quotas |
| JCasC-drift | Ret konfigurationen manuelt i UI'et | Hvordan opdages og rettes driften mod git? |
| Controller langsom | Mange samtidige builds | Thread dumps, executor-grænser, workloads til agenter |
| Webhook-udfald | Bloker webhook-endpointet | Læs Jenkins/Gitea-logs, reparér trigger |
| Image-build fejler | Manglende registry-credential | Fejl fra Kaniko, credentials, RBAC |

---

## 7. Ugentlig rytme (forslag)

En enkel rytme, der passer til 4–6 timer om ugen:

1. **Planlæg** (15 min): vælg ugens fase-mål, opret et issue.
2. **Byg** (2–3 timer): gennemfør opgaverne, commit i små bidder.
3. **Bryd** (30–60 min): gennemfør ugens game day, skriv runbook.
4. **Reflektér** (30 min): skriv 5 linjer i `docs/logbog.md`, opdatér CV-punkt.

Tilpas tempoet frit – pointen er, at hver fase efterlader et **bevis** i git.

---

## 8. Interview og portefølje

- **Kort fortalt:** "Jeg har bygget et lille JaaS-laboratorium i k3s for at
  holde mine Jenkins-kompetencer skarpe – JCasC, dynamiske pod-agenter,
  Git-integration og driftsfejlfinding."
- **Klar til at vise:** genopbygning fra git, en JCasC-ændring, et bevidst
  fejlet build du fejlfinder live.
- **Ærligt om pausen:** brug projektet som svar på "hvad har du lavet siden?" –
  ikke som undskyldning, men som bevis på, at du holder håndværket ved lige.
- **Match til huset:** du kender allerede Skatteforvaltningen og
  ejendomsvurderings­projektets Jenkins-rejse on-prem → AWS → Kubernetes. Bind
  laboratoriet direkte til den erfaring.

---

## 9. Tidsplan

| Uge | Fase | Milepæl |
| --- | --- | --- |
| 0 (2 dage) | 0 | k3s kører, git-repo oprettet |
| 1 | 1 | Jenkins genopstår fra JCasC i git |
| 2 | 2 | Første pipeline + testet shared library |
| 3 | 3 | Builds kører i pod-agenter, image i registry |
| 4 | 4 | Webhook-trigget multibranch-build |
| 5 | 5 | Kvalitetsgate + artefakt-lager |
| 6 | 6 | Vault-integration + RBAC |
| 7 | 7 | Overvågning + runbooks + game days |
| 8 | 8 | Arkitektur­dokument + demo klar |
| valgfri | 9 | Rancher + lokal VM |

> Tidsplanen er en ramme, ikke et krav. Har du en samtale før, så prioritér
> Fase 1–3 og lav en kort demo af dem.

---

## 10. Definition of Done (pr. fase)

En fase er færdig, når:

- konfiguration og kode ligger i git under den rigtige mappe,
- miljøet kan genopbygges fra git uden manuelle UI-indgreb,
- der er mindst ét **bevis** (log, skærmbillede, kørende job eller test),
- fasen har en rollback (script i `lab/<komponent>/rollback.sh` eller
  `git revert` for rene kode-faser), og den er afprøvet med `--dry-run`,
- game day'en (hvis fasen har en) er gennemført og har en runbook,
- der er skrevet en kort note i `docs/logbog.md`.

---

## 11. Næste skridt

1. Fase 0: kør `lab/k3s/bootstrap.sh` (eller trinene manuelt) og bekræft
   `kubectl get nodes`.
2. Fase 1: installér Jenkins med JCasC og commit konfigurationen.
3. Følg faserne i rækkefølge – men hop til Fase 6/7, hvis en samtale kommer
   tæt på, da de giver godt samtalestof.
