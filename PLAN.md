# Plan – Jenkins & Kubernetes-laboratorium (UFST JaaS / SRE)

> **Formålet:** at forberede mig til DevOps/SRE-rollen og skabe et personligt
> referenceværk for Jenkins, JCasC, Kubernetes og tilhørende drift.
>
> **Målet lige nu:** et kørende Jenkins i k3s, konfigureret fra git med JCasC.
> Resten af opslagets emner (pipelines, agent-pods, Gitea, Vault, test) kommer
> bagefter i samme stil: ét skridt ad gangen.
>
> **Kilder:** [`Opslag`](Opslag) ·
> [`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml)
> (kompetencebaseline og erfaringsgrundlag)

## Sådan arbejder vi

Vi tager **ét skridt ad gangen**, og hvert skridt siger fire ting:

| | |
| --- | --- |
| **Gør** | de præcise kommandoer |
| **Forventet** | hvad du skal se, hvis det virker |
| **Hvorfor** | én sætning, så du kan huske og forklare det bagefter |
| **Skriv** | hvad der noteres, og hvor |

Der er tre begreber, der går igen:

- **Bevis** er den *kørsel*, der viser at skridtet virker — ikke
  konfigurationen. `helm-values.yaml` er input; beviset er, at Jenkins starter
  ud fra den.

- **Forståelsesspørgsmål** er spørgsmål i fase-arket, som du besvarer kort med
  egne ord til sidst i fasen. De bevarer den personlige genkaldelse og linker
  til den uddybende teori.

- **Teori** forklarer hvordan og hvorfor.
- **How-to** beskriver en konkret, genbrugelig opgave.
- **Runbook** beskriver diagnose og recovery ved et symptom.
- **Reference** samler præcise versioner, navne, stier og endepunkter.

Du behøver ikke læse hele planen. Du bruger kun:

1. **Denne fil** til overblikket og til at se, hvor du er.
2. **Ét fasespor** i `docs/laerebog/` ad gangen.
3. **Teori, how-to eller runbook** afhængigt af, om du vil forstå, udføre eller
   fejlfinde.
4. **Reference** når du skal slå en præcis værdi op.

Og vi dokumenterer løbende fire steder:

| Hvor | Hvad |
| --- | --- |
| `docs/laerebog/` | Faser, trin, bevis og korte svar i egne ord. |
| `docs/teori/` | Varig viden om komponenter, samspil og tradeoffs. |
| `docs/howto/` og `docs/runbooks/` | Opgavegange og symptomdrevne procedurer. |
| `docs/reference/` | Præcise versioner, navne, stier og endepunkter. |
| `docs/bevis/fase-N/` | Det rå output, der beviser at skridtet virkede. |
| `docs/historik/logbog.md` | Korte, daterede noter om *hvad* vi gjorde og *hvorfor*. |

## Hvor er vi nu

| | |
| --- | --- |
| **Fase** | Fase 1 er sat på pause; Fase 0-opfølgning for dokumentation er aktiv |
| **Arbejdsark** | [ADR 0001](docs/beslutninger/0001-mdbook-dokumentationsmodel.md) |
| **Næste skridt** | Migrering 11: genoptag Fase 1, trin 2 med admin-secret |
| **Derefter** | Genoptag Fase 1, trin 2: opret Jenkins' admin-secret |
| **Færdig når** | Dokumentationen kan bygges som mdBook, og Fase 1 kan fortsætte uden den blandede struktur |

Den oprindelige maskine nåede Fase 1, trin 1–5. De beviser og afkrydsninger
beskriver stadig den maskine. Erstatningsmaskinen har nu k3s, `kubectl`, Helm,
kubeconfig og de fem namespaces. Jenkins' admin-secret, PVC og Helm-release
findes ikke. Trin 1 er valideret igen på erstatningsmaskinen. Fase 1 er midlertidigt
stoppet før trin 2, indtil mdBook-grundlaget er stabilt.

## Faserne

Kun Fase 0 og 1 har ark lige nu. De øvrige oprettes, når vi når dem — det er med
vilje, så planen ikke vokser foran arbejdet.

| Fase | Tema | Ark | Status |
| --- | --- | --- | --- |
| 0 | Miljø, git og grundlag | [fase-0/index.md](docs/laerebog/fase-0/index.md) | færdig 2026-12-05 |
| 1 | Jenkins på k3s med JCasC | [fase-1/index.md](docs/laerebog/fase-1/index.md) | pause; trin 1 færdig, næste er trin 2 |
| 2 | Pipelines og shared libraries | – | senere |
| 3 | Kubernetes-agenter og container-images | – | senere |
| 4 | Git & GitHub-integration (webhooks) | – | senere |
| 5 | Kvalitet og artefakter (SonarQube, registry) | – | senere |
| 6 | Secrets og adgangsstyring (Vault) | – | senere |
| 7 | Drift, overvågning og fejlfinding | – | senere |
| 8 | Driftsdemo og vidensdeling | – | senere |
| 9 | Rancher og VM-drift (valgfri) | – | senere |

### Tværgående dokumentationsspor

Dokumentationen omstruktureres til én mdBook med separate dele til lærebog,
teori, how-to, runbooks og reference. Faserne bevares som lærebogens
læringssti. Beslutningen og migreringsrækkefølgen står i
[ADR 0001](docs/beslutninger/0001-mdbook-dokumentationsmodel.md).

Sporet hører under Fase 0 som en opfølgning, fordi det ændrer fundamentet for
både læring og drift. Det er ikke en ny fagfase. Fase 1, trin 2 genoptages, når
mdBook-grundlaget er stabilt.

## Krav fra opslaget → hvor de dækkes

| Krav i opslaget | Fase | Bevis |
| --- | --- | --- |
| Jenkins-arkitektur og fejlfinding | 1, 7 | JCasC-notat, runbooks |
| Jenkins Configuration as Code (JCasC) | 1 | `jenkins/casc/jenkins.yaml` |
| Pipelines: opsætning og rettelse | 2 | `pipelines/*.Jenkinsfile` |
| GitHub-, Artifactory- og SonarQube-integration | 4, 5 | multibranch-job, quality gate |
| Python | 2, 5, 7 | hjælpescripts |
| Groovy (shared libraries) | 2 | `shared-library/` |
| Java | 3 | eksempelapp i `apps/` |
| Bash | 0, 7 | `lab/**` |
| Kubernetes (Rancher) | 1, 3, 9 | agent-pods, Rancher |
| Docker / container-images | 3 | Kaniko-build uden Docker-daemon |
| Linux-VM-drift (vSphere) | 9 | lokal VM |
| Git/GitHub: webhooks og API | 4 | Gitea-webhook, GitHub-app |
| Secrets og adgangsstyring | 6 | Vault + RBAC |
| Automatiserede test-jobs | 2, 5 | JenkinsPipelineUnit, JUnit |
| Optimering af deployment | 1, 3 | Helm + ressourcegrænser |

## Rollback pr. fase

En fase er ikke færdig, før den kan rulles tilbage. Hvert rollback-script
skriver hvad der sker, kræver bekræftelse, og har `--dry-run` til at vise
handlingerne uden at udføre dem. Delte hjælpefunktioner ligger i
`lab/lib/common.sh`.

| Fase | Rollback | Data der går tabt |
| --- | --- | --- |
| 0 | `lab/k3s/rollback.sh` | Hele k3s-klyngen |
| 1 | `lab/jenkins/rollback.sh` | Jenkins-hjem – kun med `--delete-data` |
| 2 | `git revert` / slet Jenkinsfile | Ingen |
| 3 | slet registry-indhold / namespace | Container-images |
| 4 | `helm uninstall gitea -n gitea` | Git-repos |
| 5 | `helm uninstall sonarqube nexus` | Analyse- og artefakthistorik |
| 6 | `helm uninstall vault -n vault` | Secrets |
| 7 | fjern monitoring-releases | Metrics-historik |
| 8 | ingen (kun dokumentation) | – |

## Maskinen og arkitekturen

Kort version — resten står i [`docs/arkitektur.md`](docs/arkitektur.md):

- Erstatningsmaskinen er Debian 13, `x86_64`, **3,7 GiB RAM** og cirka 30 GB fri
  disk. RAM er fortsat den bindende begrænsning og er lavere end den
  oprindelige maskines 7 GiB.
- Den oprindelige maskine var Linux Mint 22.3 med 8 CPU og 7 GiB RAM. Gamle
  beviser og node-eksempler er historiske og skal genskabes på den nye maskine.
- Ingen Docker-daemon (`docker` er podman-emuleret). Image-builds sker derfor med
  Kaniko eller BuildKit inde i pods.
- k3s kører control plane som host-processer i `/usr/local/bin/k3s server`, ikke
  som pods. Derfor ser man aldrig apiserver eller etcd i `kubectl get pods`.
- Al konfiguration skal kunne genopbygges fra git. Det, der er klikket sammen i
  UI'et, regnes som drift og skal tilbage i JCasC.

## Definition of Done

**Et skridt** er færdigt, når:

- det står afkrydset i fase-arket med dato,
- der ligger et bevis i `docs/bevis/fase-N/`,
- der står en linje i `docs/historik/logbog.md` om hvad der blev gjort og hvorfor,
- og ændringen er committet med en fase-prefixet besked.

**En fase** er færdig, når hele arket er fyldt ud, forståelsesspørgsmålene er
besvaret kort med egne ord, den uddybende viden er placeret i referencerne, og
fasens rollback er afprøvet med `--dry-run`.

## Fase-detaljer (reference for senere)

Kort, så du kan se retningen uden at læse det nu. Uddybningen kommer i
fase-arket, når vi starter fasen.

- **Fase 2 – Pipelines og shared libraries:** declarative pipelines for en lille
  eksempelapp, fælleslogik udtrukket til en Groovy shared library, og
  JenkinsPipelineUnit-tests af den.
- **Fase 3 – Agenter og images:** kortlivede agent-pods via Kubernetes-plugin,
  container-image bygget med Kaniko, og en Java-eksempelapp som byggetarget.
- **Fase 4 – Git-integration:** Gitea i klyngen, webhooks, multibranch-pipeline —
  og den rigtige GitHub-app/token ved siden af.
- **Fase 5 – Kvalitet:** SonarQube (eller et lettere lint-alternativ),
  artefakt-lager og automatiserede test-jobs med rapport-indsamling.
- **Fase 6 – Secrets:** Vault, credential-binding i JCasC, RBAC efter least
  privilege og image-scanning.
- **Fase 7 – Drift:** overvågning, alarmer, runbooks og planlagte game days
  (fx `OOMKilled` agent-pod, node `NotReady`, PVC fuld, JCasC-drift).
- **Fase 8 – Driftsdemo og vidensdeling:** arkitekturdokument, demo-script og
  mapping til CV, arbejdsopgaver og den interne JaaS-platform.
- **Fase 9 – Rancher og VM (valgfri):** Rancher på k3s og en lokal Linux-VM, så
  "Rancher Kubernetes" og "vSphere"-kravene også er dækket.
