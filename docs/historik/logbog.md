# Logbog

Korte, daterede noter om hvad der er bygget, hvad der drillede, og hvad du
lærte. Hold det til nogle få linjer pr. post – pointen er at kunne genlæse
forløbet og bruge det til samtaler.

## Skabelon

```
### ÅÅÅÅ-MM-DD – Fase N: <tema>
- Byggede: <hvad kom op at køre>
- Drillede: <hvad var svært, og hvordan løste du det>
- Bevis: <fil / job / test / log>
- Næste: <ét konkret skridt>
```

---

### 2026-10-02 – Fase 0: Plan og grundlag
- Byggede: plan, AGENTS.md og skelet til laboratoriet lagt i git.
- Drillede: maskinen har ingen Docker-daemon, så image-builds skal køre med
  Kaniko/BuildKit i pods.
- Bevis: `PLAN.md`, `AGENTS.md`, `lab/k3s/bootstrap.sh`.
- Næste: kør bootstrap-scriptet og bekræft `kubectl get nodes`.

### 2026-10-07 – Fase 0: rollback afprøvet i praksis
- Byggede: `lab/lib/common.sh` plus rollback-scripts til Fase 0 og Fase 1.
- Drillede: `--keep-k3s` slettede `jenkins`-namespacet og dermed Helm-releasen,
  så Fase 1 skulle installeres forfra. Rollback flyttede også kubeconfig, selvom
  klyngen blev beholdt, og `/etc/hosts` blev ryddet uden at bootstrap
  gendannede posterne. Alle tre ting er nu rettet eller advaret om.
- Bevis: `docs/bevis/` (kommer), `git log`.
- Næste: installer Jenkins igen og fang beviset i `docs/bevis/fase-1/`.

### 2026-10-07 – Fase 1: chartet valideret med helm template
- Byggede: `helm template` mod det rigtige Jenkins-chart; manifesterne ligger i
  `docs/bevis/fase-1/rendered.yaml`.
- Drillede: chartet afbrød først med `[PLUGIN CONFLICT]`, fordi
  `additionalPlugins` gentog de fire plugins, chartet selv pinner (kubernetes,
  workflow-aggregator, git, configuration-as-code). Dem er fjernet – nu renderer
  det rent. Læren: `helm repo add` installerer intet, og konfiguration skal
  valideres med en kørsel, ikke læses.
- Bevis: 706 linjer, ingress-host `jenkins.lab.local`, PVC på `local-path`,
  JCasC-systembeskeden i ConfigMap'en.
- Næste: opret admin-secret og kør `helm upgrade --install`.

### 2026-10-07 – Planen lagt om: ét skridt ad gangen
- Byggede: `PLAN.md` er nu et kort overblik (489 → 154 linjer), og de præcise
  skridt ligger i fase-arkene. `docs/faser/fase-1.md` er skrevet om til otte
  trin med Gør / Forventet / Hvorfor / Skriv. `docs/arkitektur.md` forklarer
  hvad en node er, og hvorfor k3s' control plane ikke er pods.
- Drillede: planen var blevet for lang at læse forfra, og de senere faser tog
  pladsen fra den fase, vi faktisk er i. Nu læses ét dokument ad gangen, og
  fase-arkene for 2–9 oprettes først, når vi når dem.
- Bevis: `PLAN.md`, `docs/faser/fase-1.md`, `docs/arkitektur.md`.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.

### 2026-10-08 – TODO.md som indgang for en ny session
- Byggede: `TODO.md` med næste skridt, kendte fælder og en start-prompt, så en
  ny session kan komme i gang uden at læse hele historikken. Status bliver i
  `PLAN.md`, så den ikke findes to steder.
- Drillede: de ting, der har kostet tid undervejs — `-w` der blokerer,
  `--keep-k3s` der sletter namespaces, og credentials-blokken — stod kun i
  samtalen. Nu står de i filen.
- Bevis: `TODO.md`, `README.md`, `AGENTS.md`.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.

### 2026-10-11 – Fase 1: mekanikken bag trinnene skrevet ned
- Byggede: sektionen "Sådan læser du trinnene" i `docs/faser/fase-1.md`:
  hvad der sker under hvert af de otte trin (render kontra install,
  opstartsrækkefølgen i StatefulSet'en, ingress kontra port-forward,
  JCasC-reload) plus en guide til at læse `docs/bevis/fase-1/rendered.yaml`, så
  bevisfilen ikke er et uigennemskueligt artefakt.
- Drillede: `rendered.yaml` er ikke byte-stabil — `helm test`-poddens navn får
  fire tilfældige tegn ved hver render, så en ny kørsel altid giver én linje i
  `git diff`. Fælden er nu noteret i `TODO.md` og løsningen står i fasearket.
- Bevis: `docs/faser/fase-1.md`, `docs/faser/fase-1.pdf`.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.

### 2026-10-11 – Fase 1: chart-versionen pinnet
- Byggede: `--version 5.9.68` i alle helm-kommandoerne (trin 1, 3 og 7 samt
  diff-snuppet), og afsnittet "Idempotens" i `docs/faser/fase-1.md` med de fire
  akser: chart-version, controller-image, agent-image og plugins.
- Drillede: `jenkins/jenkins` uden `--version` binder til nyeste version i det
  lokale repo-indeks, så samme kommando giver forskelligt resultat over tid.
  Chartet pinner selv sine fire plugins og sit image (`appVersion` + `tagLabel`
  = 2.580.1-jdk25 for 5.9.68) — vores `lts-jdk21` erstatter den determinisme
  med en flydende tag, og `additionalPlugins` er nøgne navne.
- Bevis: `docs/bevis/fase-1/rendered.yaml` (skal køres igen efter tag-valget),
  `jenkins/helm-values.yaml`, Chart.yaml i chart 5.9.68.
- Næste: beslut image-tag, kør trin 1 igen, derefter trin 2.

### 2026-10-11 – Arkitektur: hvilken Java kører hvor
- Byggede: afsnittet "Java: tre runtimes, tre steder" i `docs/arkitektur.md`.
  De tre er maskinens apt-Java, controllerens Java (bagt ind i imaget, styret af
  `controller.image.tag`) og agent-poddenes Java (styret af imagetaggen i JCasC).
- Drillede: maskinen har kun en **JRE** — `javac` findes ikke, og maven er ikke
  installeret. Fase 2's `mvn -f tests/pom.xml test` kræver derfor først
  `sudo apt install openjdk-21-jdk-headless maven`. Fælden er noteret i
  `TODO.md`, så den ikke først dukker op midt i Fase 2.
- Bevis: `docs/arkitektur.md`, `dpkg -l 'openjdk*'`, `java -version`.
- Næste: beslut image-tag, kør trin 1 igen, derefter trin 2.

### 2026-10-11 – Fase 1: image-tags pinnet til LTS på Java 21
- Byggede: `controller.image.tag: "2.580.1-jdk21"` og
  `jenkins/inbound-agent:3385.vf1123fb_515da_-1-jdk21` i JCasC. Dermed er
  chart-version, controller-image og agent-image bundet; kun plugin-versionerne
  er tilbage som flydende akse.
- Drillede: `lts-jdk21` så fast ud, men er en flydende tag — og `lts`-navnet
  siger ikke hvilken version, man får. Opslaget på Docker Hub viste at
  **2.580.1 er Jenkins' nyeste LTS og samtidig chartets `appVersion`**, så
  pin'en rammer præcis den kombination chart 5.9.68 er bygget mod, på Java 21.
  Læren: `helm template` og Docker Hub kan svare på "hvilken version får jeg?"
  — et tag-navn kan ikke.
- Bevis: `docs/bevis/fase-1/rendered.yaml` (kørt igen med `--version 5.9.68`),
  LTS-changeloggen på jenkins.io, tag-listen fra Docker Hub.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.

### 2026-10-13 – Fase 1 trin 2: admin-secret'en oprettet
- Byggede: `jenkins-admin`-secret'en med to nøgler og et tilfældigt password,
  hentet frem med `jsonpath` + `base64 -d`. Passwordet står bevidst ikke her.
- Drillede: værdien ligger base64-kodet i k3s' datastore, har ingen revisionslog,
  og oprettelsen er en manuel kommando uden for git. Det gør trin 7 interessant:
  `--delete-data` sletter namespacet og dermed Secret'en, så genopbygningen
  giver et nyt password — "genopstå fra git" er sandt for alt undtagen
  credentials. Noten står nu ved trin 2 og i `docs/arkitektur.md`.
- Bevis: kørslen i terminalen (`secret/jenkins-admin created`), trin 2 i
  `docs/faser/fase-1.md`, "Secrets: nu og i produktion" i `docs/arkitektur.md`.
- Næste: trin 3 i fase-1-arket – `helm upgrade --install`.

### 2026-10-13 – Fase 1 trin 3: Jenkins installeret
- Byggede: `helm upgrade --install jenkins jenkins/jenkins --version 5.9.68` med
  `helm-values.yaml` og JCasC-filen via `--set-file`. `STATUS: deployed`.
- Drillede: svaret sagde `REVISION: 2` — der lå en release fra et tidligere
  forsøg, så kommandoen opdaterede i stedet for at oprette. Det er præcis den
  idempotens, `upgrade --install` er valgt for, og `helm history jenkins -n
  jenkins` viser begge revisioner. Chartets NOTES-blok er generisk og beskriver
  ting, vi allerede har gjort eller sat i git; den er nu gennemgået punkt for
  punkt i fasearket, inklusive hvad security realm og authorization strategy er,
  og hvorfor opsætningsguiden ikke dukker op.
- Bevis: `docs/bevis/fase-1/helm-install.txt`, `docs/faser/fase-1.md` trin 3.
- Næste: trin 4 – se podden blive `2/2 Running` og gem `pods.txt`.

### 2026-10-13 – Fase 1 trin 4: podden er oppe
- Byggede: intet nyt — `kubectl get pods -n jenkins -w` viser `jenkins-0` som
  `2/2 Running`, 0 restarts, med outputtet gemt i `docs/bevis/fase-1/pods.txt`.
- Drillede: `AGE` viste 47h, altså hvornår *podden* blev oprettet — ikke hvornår
  releasen blev opdateret. Det er den slags forskel, der ser forkert ud i et
  `kubectl`-output, men er korrekt, når en upgrade kører med uændrede values: så
  rører StatefulSet'en ikke podden. Noten i trin 4 viser hvordan man skiller de
  to ad, og hvordan man tjekker hvilket image der faktisk kører.
- Tjekket: podden kører `docker.io/jenkins/jenkins:2.580.1-jdk21` og sidecar'en
  `docker.io/kiwigrid/k8s-sidecar:2.11.2` — samme images som `rendered.yaml`
  foreskriver. Altså ingen forsinket rollout, men to ens revisioner.
- Bevis: `docs/bevis/fase-1/pods.txt`, `docs/faser/fase-1.md` trin 4.
- Næste: trin 5 – log ind i UI'et og bekræft systembeskeden fra git i trin 6.

### 2026-10-14 – Fase 1 trin 5: logget ind i UI'et
- Byggede: intet nyt — login på <http://jenkins.lab.local> med `admin` og
  passwordet fra trin 2.
- Drillede: det er den første ende-til-ende-bekræftelse af kæden Secret →
  chartets default-JCasC → Security Realm, for brugeren kommer fra nøglen
  `jenkins-admin-user` og passwordet fra `jenkins-admin-password`. Var JCasC
  fejlet ved opstart, kunne man ikke logge ind. Samtidig viste det sig, at
  trin 6's log-kommando manglede `-c jenkins`: podden har to containere, så
  kubectl ville ellers afvise den med "a container name must be specified".
- Bevis: login (ingen fil endnu); det egentlige bevis på at konfigurationen
  kommer fra git ligger i trin 6.
- Næste: trin 6 – systembeskeden på forsiden, skærmbillede og `jcasc-logs.txt`.

### 2026-12-04 – Dokumentationen afstemt med den nye jobsituation
- Byggede: README beskriver nu laboratoriet som forberedelse og referenceværk
  til den nye rolle. Hvert faseark har fået et teoriafsnit om fasens
  komponenter og deres samspil, og AGENTS.md, PLAN.md og TODO.md peger på den
  samme aktuelle tilstand. Fremtidige commits får traileren
  `Assisted-by: Codex (deepseek-flash)` gennem en tracked `commit-msg`-hook.
- Drillede: AGENTS.md pegede stadig på installation som næste skridt, mens
  Jenkins allerede kørte. Fase 0 var samtidig markeret færdig uden bevaret
  bevis, rollback-dry-run eller selvtest. Den er nu beskrevet som gennemført i
  praksis med dokumentationsgæld i stedet for formelt lukket.
- Bevis: `git diff`, fasearkene og de indtil nu gemte filer under
  `docs/bevis/fase-1/`.
- Næste: trin 6 – bekræft systembeskeden fra git og gem skærmbillede samt
  `jcasc-logs.txt`.

### 2026-12-04 – Maskinskifte og forudsætninger dokumenteret
- Byggede: README har fået en samlet vej til en ny maskine med afhængigheder,
  installation af `kubectl`, forventningen om automatisk kubeconfig og en
  kontrolsekvens. PLAN, TODO, AGENTS og begge faseark skelner nu mellem den
  oprindelige maskines historik og erstatningsmaskinens aktuelle tilstand.
- Drillede: den gamle dokumentation antog, at k3s, `kubectl`, Helm og
  `~/.kube/config` allerede fandtes, fordi den beskrev den oprindelige laptop.
  `bootstrap.sh` fortsatte desuden med en advarsel, hvis `kubectl` manglede.
  Scriptet stopper nu før ændringer, hvis `curl`, `kubectl` eller `sudo` mangler.
- Bevis: `command -v` viste hverken k3s, `kubectl` eller Helm, og
  `~/.kube/config` var fraværende. `bash -n` og `git diff --check` verificerer
  ændringerne uden at kræve en klynge.
- Næste: installér `kubectl`, kør `./lab/k3s/bootstrap.sh --with-hosts`, og gem
  de nye Fase 0-beviser.

### 2026-12-04 – Fase 0 genopbygget på erstatningsmaskinen
- Byggede: k3s og kubectl `v1.37.3`, Helm `v3.22.1`, kubeconfig, Traefik,
  coredns, metrics-server, local-path-provisioner og de fem lab-namespaces på
  den nye Debian-maskine.
- Tjekket: noden `kristian-80xr` er `Ready`, og de rå outputs ligger i
  `docs/bevis/fase-0/`. De to `Completed` Helm-installationspods er afsluttede
  engangsjob, ikke fejl.
- Drillede: k3s-API'et på loopback er fortsat blokeret i agentens
  standardsandkasse. Verifikationen blev derfor kørt som læsende
  `kubectl get`-kald med midlertidig adgang.
- Næste: kør rollback-scriptet med `--dry-run`, gem outputtet, og besvar
  Fase 0-selvtesten.

### 2026-12-04 – Handover-prompt opdateret
- Byggede: TODO's start-prompt beskriver nu den bootstrappede erstatningsmaskine,
  det gemte Fase 0-bevis, rollback-dry-run og den korrekte genstart af Fase 1.
- Drillede: den gamle prompt kunne få en ny session til at tro, at Jenkins allerede
  kørte på den aktive maskine, eller at Fase 1 skulle genoptages ved trin 6.
- Bevis: `TODO.md` og `git diff`.
- Næste: Fase 0 rollback-dry-run og selvtest.

### 2026-12-05 – Fase 0: rollback-dry-run bevaret
- Byggede: `lab/k3s/rollback.sh --dry-run` blev kørt på erstatningsmaskinen, og
  den rå udskrift ligger i `docs/bevis/fase-0/rollback-dryrun.txt`.
- Tjekket: scriptet viste fjernelse af hele k3s-klyngen, lab-linjerne i
  `/etc/hosts` og den genererede kubeconfig som planlagte handlinger. Ingen af
  de destruktive kommandoer blev udført.
- Bevis: `docs/bevis/fase-0/rollback-dryrun.txt`.
- Næste: besvar Fase 0-selvtesten med egne ord, før Fase 0 lukkes.

### 2026-12-05 – Fase 0 lukket
- Byggede: forståelsesspørgsmålene blev besvaret med egne ord om containerd/Docker,
  kubeconfig og valget af k3s frem for k3d.
- Drillede: besvarelserne blev kontrolleret mod `bootstrap.sh`, rollback-scriptet
  og de gemte kørselsbeviser; k3d-portmapping er beskrevet som
  versionsafhængig i stedet for som en fast begrænsning.
- Bevis: `docs/faser/fase-0.md` og `docs/bevis/fase-0/rollback-dryrun.txt`.
- Næste: Fase 1, trin 1 – validér Jenkins-chartet med `helm template`.

### 2026-12-05 – Emneopdelt referenceværk oprettet
- Byggede: `docs/referencer/` med et fælles indeks og tre artikler om
  containerd/Docker, kubeconfig samt k3s/k3d. Fase 0-arket beholder korte svar
  i egne ord og linker til uddybningen.
- Drillede: den lange AsciiDoc-chat blev brugt som kildemateriale, men Markdown
  er fortsat kanonisk. To versionsafhængige formuleringer blev præciseret, før
  indholdet blev flyttet.
- Bevis: `docs/referencer/` og de opdaterede links i `docs/faser/fase-0.md`.
- Næste: Fase 1, trin 1 – validér Jenkins-chartet med `helm template`.

### 2026-12-05 – Kildefilerne versioneret
- Byggede: `Opslag` og `2026-09-22_ufst-2-jenkins.toml` blev fjernet fra
  `.gitignore` og tilføjet til git, fordi begge er offentligt tilgængelige.
- Tjekket: README og arkitekturdokumentet beskriver nu samme beslutning.
- Bevis: `docs/bevis/fase-0/tracked-sources.txt`.
- Næste: Fase 1, trin 1 – validér Jenkins-chartet med `helm template`.

### 2026-12-05 – Fase 1, trin 1 genskabt på ny maskine
- Byggede: Jenkins-chart-repoet blev tilføjet, og chart `5.9.68` blev renderet
  med de committede values og JCasC-filen.
- Tjekket: renderet er 710 linjer og indeholder image `2.580.1-jdk21`,
  `local-path`-PVC, ressourcegrænser og ingressen `jenkins.lab.local`. Efter
  filtrering af Helm-testpoddens tilfældige navn er der ingen forskel fra det
  tidligere snapshot.
- Bevis: `docs/bevis/fase-1/rendered.yaml`.
- Næste: trin 2 – opret den throwaway admin-secret.

### 2026-12-08 – Fase 0: mdBook-dokumentationsmodel besluttet
- Byggede: ADR 0001 fastlægger én mdBook med separate dele til lærebog, teori,
  how-to, runbooks, reference, beslutninger, bevis og historik. Faserne bevares
  som lærebogens rækkefølge.
- Drillede: `fase-1.md` og de nuværende referencer blander læring, teori,
  kommandoer og fejlfinding. Migreringen skal derfor ske trinvist uden at
  flytte indhold og ændre den faglige betydning i samme skridt.
- Tjekket: de ændrede Markdown-filer kan parses med `pandoc`, og
  `git diff --check` rapporterer ingen formateringsfejl.
- Bevis: `docs/beslutninger/0001-mdbook-dokumentationsmodel.md` og
  `git diff`.
- Næste: opret `book.toml`, `docs/SUMMARY.md` og bogens forside.

### 2026-12-08 – Fase 0: mdBook-skelet oprettet
- Byggede: `book.toml`, `docs/SUMMARY.md`, bogens forside og et ignoreret
  `book/`-output. Den første navigation bruger de eksisterende fase- og
  referencedokumenter uden at flytte indhold.
- Drillede: `mdbook` var ikke installeret. Efter installation af `v0.5.4` via
  Cargo skulle `build-dir` flyttes fra `[book]` til `[build]` i forhold til
  ældre konfigurationseksempler.
- Bevis: `book.toml`, `docs/SUMMARY.md`, `docs/index.md` og en vellykket
  `mdbook build` med versionsoutput gemt i
  `docs/bevis/fase-0/mdbook-build.txt`.
- Næste: opret lærebogens faseindgange uden at omskrive fagligt indhold.

### 2026-12-08 – Fase 0: læringssti og faseindgange oprettet
- Byggede: `docs/laerebog/` med en læringsstiforside og tynde indgange til
  Fase 0 og 1. Indgangene beskriver læringsmål og forløb og linker til de
  eksisterende, kanoniske faseark.
- Drillede: indholdet er bevidst ikke flyttet endnu. Det holder de nuværende
  links og beviser stabile, mens mdBook-navigationen kommer på plads.
- Bevis: `docs/laerebog/` og
  `docs/bevis/fase-0/mdbook-build-trin-2.txt`.
- Næste: split `docs/faser/fase-1.md` i faseoversigt og små trinsider.

### 2026-12-08 – Fase 0: Diátaxis-baggrund dokumenteret
- Byggede: ADR 0001 forklarer nu Diátaxis' fire dokumentformer og hvordan
  lærebog, how-to, runbooks, reference og teori relaterer sig til dem.
- Drillede: modellen beskrives som et redskab til at vælge dokumentets formål,
  ikke som et krav om fire separate mapper.
- Bevis: `docs/beslutninger/0001-mdbook-dokumentationsmodel.md`.
- Næste: split `docs/faser/fase-1.md` i faseoversigt og små trinsider.

### 2026-12-08 – Fase 1: lærebogen opdelt i trinsider
- Byggede: Det 630 linjer store Fase 1-ark blev opdelt i en faseoversigt, tre
  midlertidige baggrundssider og otte selvstændige trinsider. Den gamle sti er
  nu kun en kompatibilitetssti.
- Drillede: Indholdet blev flyttet mekanisk, mens status og navigation blev
  gjort tydeligere. Teorien ligger stadig under Fase 1 og flyttes først senere
  til `docs/teori/`.
- Bevis: `docs/laerebog/fase-1/` og
  `docs/bevis/fase-0/mdbook-build-trin-3.txt`.
- Næste: split Fase 0 på samme måde, så begge faser følger samme lærebogsform.

### 2026-12-08 – Fase 0: lærebogen opdelt i trinsider
- Byggede: Det samlede Fase 0-ark blev opdelt i en faseoversigt, en
  baggrundsside og seks trinsider. Referencerne peger nu på det nye
  spørgsmålskapitel i stedet for det gamle faseark.
- Drillede: Det praktiske forløb blev gjort eksplicit med Gør / Forventet /
  Hvorfor / Skriv, mens teori og kørselsbevis blev adskilt.
- Bevis: `docs/laerebog/fase-0/` og
  `docs/bevis/fase-0/mdbook-build-trin-4.txt`.
- Næste: flyt teori fra fasebaggrunden til `docs/teori/`.

### 2026-12-08 – Fase 0: teori flyttet til emneopdelte kapitler
- Byggede: Teori fra Fase 0 og 1 blev flyttet til seks emnesider under
  `docs/teori/`. Lærebogen beholder kun mål, trin og links.
- Drillede: Helm, JCasC, credentials, StatefulSet, ingress, bevis og
  genopbygning blev skilt i selvstændige forklaringer. De gamle
  baggrundssider blev fjernet for at undgå dobbelt vedligeholdelse.
- Bevis: `docs/teori/` og
  `docs/bevis/fase-0/mdbook-build-trin-5.txt`.
- Næste: opdel de nuværende referenceartikler i teori, how-to og runbooks.

### 2026-12-08 – Fase 0: referencer opdelt efter dokumentformål
- Byggede: De tre blandede referenceartikler blev opdelt i teori, fire
  how-to-kapitler, seks runbooks og et referencekapitel med versioner,
  namespaces og endepunkter.
- Drillede: Gamle links bevares som kompatibilitetsstier, mens nyt indhold nu
  skal placeres efter ét kanonisk formål.
- Bevis: `docs/howto/`, `docs/runbooks/`, `docs/reference/` og
  `docs/bevis/fase-0/mdbook-build-trin-6.txt`.
- Næste: gennemgå dækningen og udbyg de manglende how-to- og runbookgange.

### 2026-12-08 – Fase 0: how-to- og runbookdækning udbygget
- Byggede: Dækningsmatrix for Fase 0–1 samt ni nye how-to-kapitler og otte nye
  runbooks. Lærebogens trin linker nu også til de genbrugelige procedurer.
- Drillede: Dokumenterne skelner mellem verificeret indhold og forberedte
  procedurer, som først kan afprøves, når den relevante Jenkins-tilstand findes
  på erstatningsmaskinen.
- Bevis: `docs/reference/dokumentationsdaekning.md` og
  `docs/bevis/fase-0/mdbook-build-trin-7.txt`.
- Næste: færdiggør og validér referencekapitlet mod den aktive maskine.

### 2026-12-08 – Fase 0: referencekapitlet valideret mod aktiv maskine
- Byggede: Referencekapitlet har nu versioner, Jenkins-konfiguration, hosts,
  services, filer, stier og kommandoer. Fakta blev kontrolleret med read-only
  `kubectl`- og `helm`-kald mod den aktive klynge.
- Drillede: `sudo k3s crictl` kræver interaktiv password på maskinen, så
  runtimeversionen blev taget fra nodens `CONTAINER-RUNTIME`-felt. How-to- og
  runbookkommandoerne er rettet til at vise `sudo`, hvor det er nødvendigt.
- Bevis: `docs/bevis/fase-0/reference-validation-2026-12-08.txt` og
  `docs/bevis/fase-0/mdbook-build-trin-8.txt`.
- Næste: flyt relevante arkitekturvalg og logbogen til de sidste dokumentmål.

### 2026-12-08 – Fase 0: historik og arkitekturvalg samlet
- Byggede: Logbogen er flyttet til `docs/historik/logbog.md`, med en
  kompatibilitetssti på den gamle placering. ADR 0002–0004 dokumenterer k3s på
  hosten, adskillelsen af Helm og JCasC samt pinning af chart og images.
- Drillede: Alle aktive referencer til logbogen og arkitekturvalgene blev
  opdateret. Den gamle logbogssti bevares, så historiske links ikke knækker.
- Bevis: `docs/beslutninger/`, `docs/historik/logbog.md` og
  `docs/bevis/fase-0/mdbook-build-trin-9.txt`.
- Næste: tilføj CI/linkkontrol og kontrollér build fra et rent checkout.

### 2026-12-08 – Fase 0: dokumentationskontrol og CI tilføjet
- Byggede: `scripts/check-docs.sh` bygger bogen og kalder en selvstændig
  linkchecker for både Markdown og genereret HTML. GitHub Actions-workflowen
  kører samme kontrol ved push, pull request og manuel start.
- Drillede: Første kørsel fandt reelle links til filer uden for bogen,
  `README.md`-sti og mappe-links uden `index.html`. Kilderne og checkerens
  håndtering af mdBooks `print.html`/`404.html` blev rettet.
- Tjekket: positiv kørsel med 401 Markdown-links og 1.912 HTML-links samt en
  negativ test, hvor et midlertidigt brudt link gav exitkode 1.
- Bevis: `docs/bevis/fase-0/docs-ci-validation-2026-12-08.txt`.
- Næste: genoptag Fase 1, trin 2, og opret den throwaway admin-secret.

### 2026-12-08 – Handover til Fase 1, trin 2
- Byggede: `TODO.md` er skrevet som en komplet handover for næste session med
  den aktuelle `trunk`-status, grøn dokumentations-CI og den verificerede
  klyngetilstand.
- Drillede: Handoveren fjerner den gamle migreringskontekst og gør
  secret-oprettelsen, beviskravet og de vigtigste fælder til næste konkrete
  arbejdsgang.
- Bevis: `TODO.md` og den grønne GitHub Actions-kørsel `48176550621`.
