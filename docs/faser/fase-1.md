# Fase 1 – Jenkins på k3s med JCasC

← [PLAN.md](../../PLAN.md) · **Status: trin 1 gennemført 2026-12-05** · Næste: trin 2

**Målet med fasen:** Jenkins kører i klyngen, og hele dets konfiguration kommer
fra git via JCasC. Når fasen er slut, kan vi slette deploymentet og bygge det op
igen fra git alene — uden at klikke i UI'et.

> **Maskinskifte:** Trin 1–5 blev gennemført på den oprindelige laptop. Den
> aktuelle maskine har klynge og kubeconfig, men hverken admin-secret, PVC
> eller Jenkins-release. [Fase 0](fase-0.md) er lukket, og trin 1 er valideret
> igen her. Trin 2–5 skal gentages, før trin 6 forsøges. De øvrige gamle
> beviser dokumenterer stadig den oprindelige maskine.

## Teori

Fase 1 forbinder ønsket konfiguration i git med en kørende Jenkins-controller i
Kubernetes. Der er to inputfiler, men flere Kubernetes- og Jenkins-komponenter
skal samarbejde for at føre dem frem til den kørende tilstand.

| Komponent | Rolle i samspillet |
| --- | --- |
| Helm-chart og values | Chartet leverer skabelonerne; `jenkins/helm-values.yaml` bestemmer image, ressourcer, ingress, PVC og Jenkins' deployment-lag |
| `jenkins/casc/jenkins.yaml` | Jenkins' ønskede konfiguration, herunder systembesked og Kubernetes-cloud til agent-pods |
| ConfigMap | Chartet pakker JCasC-indholdet fra `--set-file` ind i en ConfigMap, som podden kan montere |
| StatefulSet | Opretter den stabile pod `jenkins-0` og knytter den til Jenkins-hjemmet |
| PVC og local-path | Bevarer `JENKINS_HOME` med jobs, plugins og historik, så data ikke afhænger af poddens levetid |
| Init-containere | Kopierer JCasC-filer på plads og installerer de ønskede plugins, før controlleren starter |
| `jenkins`-containeren | Kører Jenkins-controlleren og indlæser konfigurationen gennem JCasC-pluginnet |
| `config-reload`-sidecar | Overvåger ConfigMap-ændringer og beder Jenkins om at genindlæse JCasC uden en fuld pod-genstart |
| Secret | Leverer admin-bruger og password uden at hemmeligheden ligger i git |
| Service og Ingress | Giver et stabilt internt endepunkt og eksponerer Jenkins gennem Traefik på `jenkins.lab.local` |
| Kubernetes-plugin | Læser cloud-konfigurationen fra JCasC og opretter kortlivede agent-pods, når et build har brug for en executor |

Samspillet ved installation og opstart er:

1. Helm læser chart, values og JCasC-filen og renderer Kubernetes-manifester.
2. `helm upgrade --install` sender manifesterne til API-serveren og gemmer
   releasen som en revision i namespacet.
3. StatefulSet-controlleren opretter `jenkins-0`, og PVC'en bliver poddens
   persistente `JENKINS_HOME`.
4. Init-containerne kopierer JCasC-filen fra ConfigMap'en og installerer
   plugins.
5. Controlleren starter med `CASC_JENKINS_CONFIG` og indlæser Jenkins'
   indstillinger. `config-reload` holder derefter konfigurationen synkroniseret.
6. Traefik modtager trafik til `jenkins.lab.local`, sender den gennem
   `Service jenkins` og videre til podden.
7. Når et build skal køre, bruger controlleren Kubernetes-plugin og
   `jenkins-agent`-serviceaccounten til at oprette en midlertidig agent-pod.

Kontrollen sker i flere lag: Helm styrer deployment-revisionen, Kubernetes
reconciler pods og Services mod den ønskede tilstand, mens JCasC styrer Jenkins'
interne konfiguration. Beviset på, at lagene virker sammen, er derfor ikke en
konfigurationsfil, men en kørende pod, et vellykket login, systembeskeden fra
git og senere et build på en dynamisk agent.

## De to filer (input, ikke bevis)

| Fil | Lag | Hvem læser den |
| --- | --- | --- |
| `jenkins/helm-values.yaml` | Deployment: image, CPU/RAM, ingress, plugins, RBAC | Helm |
| `jenkins/casc/jenkins.yaml` | Konfiguration: Jenkins' egne indstillinger og agent-cloud | JCasC ved opstart |

Du "kører" ikke YAML-filerne direkte. Helm oversætter den første til
Kubernetes-ressourcer, og JCasC-pluginnet læser den anden, når Jenkins starter.
Det er kørslen, der er beviset.

---

## Sådan læser du trinnene

Hvert trin har fire dele, og de betyder hver sit:

- **Gør** – den ene kommando, der flytter noget.
- **Forventet** – hvordan du ser, at det gik godt, uden at slå op.
- **Hvorfor** – hvad skridtet gør for fasen, og hvad der går galt uden det.
- **Skriv** – den fil i `docs/bevis/fase-1/`, der gør kørslen efterprøvelig
  bagefter.

Nedenfor følger mekanikken bag hvert trin i samme rækkefølge: hvad der egentlig
sker i klyngen, og hvorfor skridtet er nødvendigt.

### Trin 1 – `helm template`: oversæt uden at installere

Helm er en skabelon-motor. Et chart er en mappe med skabeloner (`StatefulSet`,
`Service`, `ConfigMap` …) med huller i, og values er det, der fylder hullerne
ud. `helm template` kører den oversættelse lokalt og printer resultatet til
stdout: **ingen forbindelse til klyngen, ingen release, ingen pods.** Derfor kan
skridtet køres, før der overhovedet findes noget at installere i. (Chartet selv
hentes fra repoet og caches under `~/.cache/helm` — det kræver netadgang første
gang for en given version, men aldrig en klynge.)

- `-f jenkins/helm-values.yaml` lægger dine values oveni chartets defaults. Det
  er herfra `numExecutors: 0`, ressourcegrænserne, `jenkins.lab.local` og
  `local-path`-PVC'en kommer.
- `--set-file …` lægger *indholdet* af `jenkins/casc/jenkins.yaml` ind som én
  værdi, som chartet pakker i en ConfigMap. Det er den forbindelse, der gør
  `jenkins.yaml` til en del af installationen, uden at den blandes ind i
  values-filen. Backslash'en i `lab\.yaml` er nødvendig, fordi `.` i `--set`
  ellers betyder "gå et niveau ned".
- `>` gemmer stdout i en fil. Konfiguration er input, kørslen er beviset.

Værdien er, at skridtet er billigt og fanger fejl, før de koster noget:
`[PLUGIN CONFLICT]` var en fejl i `helm-values.yaml`, og den ville have
efterladt en halvfærdig release, hvis den først var ramt i trin 3. Til gengæld
validerer `helm template` **ikke** mod API-serveren — et image-tag eller en
plugin-version, der ikke findes, viser sig først ved install og opstart.

### Trin 2 – `kubectl create secret`: credentials ud af git

Ét API-kald, der gemmer to nøgler i namespacet `jenkins`. `--from-literal`
betyder, at værdien står på kommandolinjen, mens den oprettes, og base64 i
objektet er **kodning, ikke kryptering**. Pointen er ikke kryptografien, men at
passwordet ikke ligger i git: `helm-values.yaml` refererer kun secret'ens *navn*
via `controller.admin.existingSecret`, og chartet læser værdien ind i Jenkins
ved opstart.

Det er samme mønster, fase 6 gentager med Vault — og grunden til, at logbogen
kun nævner at secret'en *findes*, ikke hvad den indeholder.

### Trin 3 – `helm upgrade --install`: nu rammer det klyngen

`--install` betyder "opret, hvis den ikke findes"; `upgrade` betyder "opdater,
hvis den gør". Samme kommando kan derfor køres igen og igen, og det er den
egenskab, der gør konfiguration-i-git mulig i praksis. Helm sender de samme
manifester som i trin 1 til API-serveren, opretter objekterne, gemmer en
release-record i en Secret (`sh.helm.release.v1.jenkins.v1`) i namespacet og
sætter status til `deployed`.

To ting at bide mærke i: revisionen tæller op, så anden kørsel giver `REVISION:
2` (`helm history jenkins -n jenkins` viser hvad der blev ændret hvornår), og
release-tilstanden bor *i namespacet* — sletter man namespacet, er releasen væk.
Det var netop fælden fra fase 0.

### Trin 4 – podden bliver klar: StatefulSet, ikke Deployment

Manifestet er en `StatefulSet`. Forskellen i praksis: podden får et fast navn
(`jenkins-0`) og bindes til én PVC, så `JENKINS_HOME` med jobs, plugins og
historik overlever en genstart. En `Deployment` ville give tilfældige pod-navne
og ikke passe til en applikation, der ejer sin tilstand.

Rækkefølgen, som `Init:0/1` og `PodInitializing` afspejler:

1. `config-reload-init` (et sidecar-image) lægger JCasC-filerne i det delte
   volume på `/var/jenkins_home/casc_configs`.
2. `init` kører `apply_config.sh`, der installerer de pinned plugins i den
   persistente plugin-mappe. Det tager typisk det meste af ventetiden, fordi
   plugins hentes fra nettet.
3. `jenkins` starter controlleren med
   `CASC_JENKINS_CONFIG=/var/jenkins_home/casc_configs`, og
   `config-reload`-sidecar'en holder øje med ændringer. Derfor ender podden på
   `2/2` og ikke `1/1` — den anden container er sidecar'en.

PVC'en bindes af `local-path-provisioner`, som er en rigtig pod i `kube-system`;
på en enkelt node betyder det bare en mappe under
`/var/lib/rancher/k3s/storage/`. Og `kubectl get pods -w` er en strøm, ikke et
kommando-output: den blokerer, indtil du afbryder med `Ctrl-C`.

### Trin 5 – ind i UI'et: to veje til samme pod

- `http://jenkins.lab.local` går DNS-opslag (via `/etc/hosts`, lagt ind af
  `bootstrap.sh --with-hosts`) → Traefik-podden i `kube-system` → `Service
  jenkins` → pod. Det kræver en `Ingress` med netop det hostnavn, og det er
  grunden til, at hostnavnet hører til i values.
- `kubectl port-forward` er en tunnel gennem API-serveren direkte til pod'ens
  port — uden om hosts-fil, DNS og ingress. Den virker derfor, når ingressen
  ikke gør, og det er derfor, den er nævnt som reserve.

Login bruger det password, secret'en i trin 2 blev oprettet med.
`jsonpath`-udtrækket henter feltet ud af API-objektet, og `base64 -d` afkoder
det.

### Trin 6 – beviset: konfigurationen kommer fra git

Her mødes de to lag. Jenkins har læst `/var/jenkins_home/casc_configs` —
indholdet af `jenkins/casc/jenkins.yaml`, pakket i en ConfigMap i trin 1 og lagt
på plads i trin 4. Systembeskeden findes kun i den fil, så hvis teksten står på
forsiden, er filen både læst og anvendt af det kørende system.

Log-tjekket er det svage bevis; at *mangle* fejl beviser ikke, at noget virker.
Teksten i UI'et er det stærke, fordi den kun kan komme fra git. Og fordi
`config-reload`-sidecar'en poster til `/reload-configuration-as-code/`, virker
det også uden pod-genstart: retter man `jenkins.yaml`, er det nok at køre trin 3
igen og vente et øjeblik.

### Trin 7 – genopstå fra git alene

`rollback.sh --delete-data` fjerner Helm-releasen *og* PVC'en — altså
Jenkins-hjemmet med jobs, builds og historik. Derefter kører man præcis samme
`helm upgrade --install` som i trin 3, og det, der kommer op, kan ikke komme
andre steder fra end git: der er ingen gammel `JENKINS_HOME` tilbage at arve
fra.

Det er testen af hele fasens præmis. Så længe der lå data i PVC'en, kunne man
ikke vide, om konfigurationen kom fra filerne eller fra tidligere klik i UI'et.
Øvelsen er destruktiv, så den kræver `--dry-run` først og et bevidst valg om, at
der ikke er noget at tabe i laboratoriet.

### Trin 8 – luk fasen

Forståelsesspørgsmålene er ikke en formssag: de korte svar bevarer den
personlige genkaldelse, mens referencerne rummer den uddybende forklaring.
Logbogen svarer på *hvad og hvorfor*, `PLAN.md` holder status, og commit'en gør
fasen efterprøvelig i historikken.

### Sådan læser du `docs/bevis/fase-1/rendered.yaml`

Filen er et **snapshot af en kørsel**, ikke konfiguration. Den viser ikke, hvad
der *bør* være i klyngen — den viser, hvad Helm ville sende af sted, dengang
trinnet blev kørt.

Man behøver ikke læse 710 linjer for at orientere sig:

```bash
grep -n '^kind:' docs/bevis/fase-1/rendered.yaml   # hvad indeholder filen?
grep -n 'host: ' docs/bevis/fase-1/rendered.yaml   # ingressens hostnavn
```

`kind:`-linjerne giver indholdet: to ServiceAccounts, tre ConfigMaps (hvoraf én
er JCasC-filen), én PVC, to Roles og to RoleBindings (agent-scheduling og
casc-reload), to Services, en StatefulSet og en Ingress. Konkret værd at se
efter:

| Hvad | Hvorfor det er værd at se |
| --- | --- |
| `data: lab.yaml.yaml` | JCasC-filen ligger nu i chartets ConfigMap. Nøglen får et ekstra `.yaml`, fordi chartet selv tilføjer suffikset |
| `storageClassName: "local-path"` | PVC'en lander på k3s' indbyggede provisioner, ikke på en `hostPath` |
| `cpu: "2"` / `memory: 2Gi` | RAM-vagten: grænsen skal matche `helm-values.yaml`, ellers er values ikke nået frem |
| `host: "jenkins.lab.local"` | Ingressen peger på det navn, `/etc/hosts` skal kende |
| `image: … 2.580.1-jdk21` | At image-tagget blev det, du bad om (`jenkins`-containeren i StatefulSet'en) |
| `helm.sh/chart: jenkins-5.9.68` | Chart-versionen, altså den skabelon-udgave der blev oversat |

Filen er **ikke byte-stabil**: den sidste ressource er en `helm test`-pod, og
dens navn indeholder fire tilfældige tegn (`jenkins-ui-test-lhinx`). Renderer
man igen, ændrer den linje sig altid. En `git diff` på filen viser derfor
rutinemæssigt én ændret linje — filtrér den væk for at se de reelle ændringer:

```bash
helm template jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > /tmp/rendered-ny.yaml
diff -u <(grep -v 'jenkins-ui-test-' docs/bevis/fase-1/rendered.yaml) \
        <(grep -v 'jenkins-ui-test-' /tmp/rendered-ny.yaml)
```

Filen må gerne committes: admin-credentials kommer fra en Secret, som kun
*refereres* ved navn (`existingSecret`), så der ligger ingen hemmeligheder i
renderet.

### Sådan læser du Helm-chartets NOTES

Efter `helm upgrade --install` printer chartet en fast NOTES-blok. Den er
skrevet til *alle*, der installerer chartet — også dem, der ikke bruger JCasC —
så flere af punkterne beskriver arbejde, vi allerede har gjort i git.

| Punkt | Hvad det betyder her |
| --- | --- |
| 1. Hent passwordet | Læser den samme værdi som trin 2's `jsonpath`-kommando, bare inde fra podden (`/run/secrets/additional/chart-admin-password`) |
| 2. Besøg URL'en | `http://jenkins.lab.local` — ingressen fra `helm-values.yaml` plus posten i `/etc/hosts` |
| 3. Login | Brugernavnet `admin` kommer fra nøglen `jenkins-admin-user` i din Secret |
| 4. Security realm og authorization strategy | Chartets generiske råd. Begge dele er allerede sat via JCasC — se nedenfor |
| 5. JCasC via `configScripts` i din `values.yaml` | Præcis det trin 3 gør. "values.yaml" er chartets values-fil, altså `jenkins/helm-values.yaml` |

Punkt 4 svarer på to forskellige spørgsmål. `securityRealm` er
*autentificering*: hvem er du, og hvordan beviser du det (Jenkins' egen
brugerdatabase, LDAP, OIDC/SSO …). `authorizationStrategy` er *autorisering*:
hvad må en identitet, når den først er lukket ind (matrix, projektroller, eller
"alle indloggede må alt"). Uden JCasC ville man svare på begge i
opsætningsguiden ved første login.

Hos os er svaret allerede givet, og det er derfor guiden ikke dukker op:
chartets `defaultConfig: true` leverer en JCasC-fil med `securityRealm: local`
(brugeren fra din Secret, `allowsSignup: false`) og
`authorizationStrategy: loggedInUsersCanDoAnything`, og chartets
`apply_config.sh` slår opsætningsguiden fra. Se det i
`docs/bevis/fase-1/rendered.yaml`. Det er også derfor
`jenkins/casc/jenkins.yaml` bevidst *ikke* sætter de to felter — to steder der
bestemmer det samme giver drift. `loggedInUsersCanDoAnything` betyder "enhver,
der kan logge ind, må alt", hvilket er fint i et lukket laboratorium og det
første, man strammer i produktion.

Punkt 5 er trin 3, beskrevet generisk. `controller.JCasC.configScripts` er en map
fra filnavn til YAML-indhold; chartet lægger hver post i en ConfigMap, mønter
den på `/var/jenkins_home/casc_configs`, og JCasC læser den ved opstart. Man kan
skrive indholdet direkte i `values.yaml` — det er det, chartet hentyder til —
men vi sender det med `--set-file` fra `jenkins/casc/jenkins.yaml`, så
konfigurationen har sin egen fil i git i stedet for at ligge begravet i values.
Nøglenavnet i ConfigMap'en får et ekstra `.yaml` (`lab.yaml.yaml`), fordi chartet
selv tilføjer suffikset.

### Idempotens: hvorfor `--version` og en fast tag

`jenkins/jenkins` er en **reference**, ikke en version. Uden `--version` binder
Helm den til den nyeste version i det *lokale* repo-indeks
(`~/.cache/helm/repository/jenkins-index.yaml`), som `helm repo add` og
`helm repo update` opdaterer. Samme kommando giver derfor forskelligt resultat
på to maskiner, og på samme maskine to gange med en `repo update` imellem. Det
er den flyden, der gør trin 1 og trin 3 svære at gentage.

Der er fire akser, og tre af dem flyder, hvis man ikke binder dem:

| Akse | Flydende | Bundet |
| --- | --- | --- |
| Chart-versionen | `jenkins/jenkins` = nyeste i indekset | `--version 5.9.68` |
| Controller-image | `tag: "lts-jdk21"` følger nyeste LTS på Java 21 | `tag: "2.580.1-jdk21"` |
| Agent-image (JCasC) | `inbound-agent:latest-jdk21` | `inbound-agent:3385.vf1123fb_515da_-1-jdk21` |
| Plugins | de seks i `additionalPlugins` er nøgne navne og hentes som "nyeste" ved første opstart | `installPlugins` med versioner, som chartet selv gør for sine fire |

Chart-versionen er den vigtigste at binde først, fordi den binder fire ting på
én gang: skabelonerne, chartets defaults, de fire pinnede plugins
(`kubernetes:4557.…`, `workflow-aggregator:608.…`, `git:5.10.1`,
`configuration-as-code:2133.…` for 5.9.68) og det `appVersion`, som
controller-imaget udledes af. Chartets eget default for imaget er nemlig
deterministisk — `appVersion` + `tagLabel`, altså `2.580.1-jdk25` for 5.9.68 —
så `lts-jdk21` erstattede determinisme med en flydende tag. Den er nu pinnet til
`2.580.1-jdk21` (2026-10-11): samme kerne som chartets `appVersion` og samme
Java-version som agent-imaget.

Tre af de fire akser er dermed bundet. Plugins er den sidste, og den hører til
fase 2, hvor `additionalPlugins` skal have versioner — eller afløses af
`installPlugins` med en komplet liste.

En detalje om `pullPolicy: IfNotPresent`: den gør en flydende tag værre, fordi
noden beholder det gamle pull, selv om taggen er flyttet. Med en fast tag er
den bare en optimering.

Den praktiske aftale bliver derfor: chart-version og image-tag pinnes, og
`helm repo update` er en bevidst handling man gør *før* et versionsløft — ikke
en del af den rutinemæssige install. Et versionsløft er sin egen lille opgave:
bump begge tal, render til `/tmp`, filtreret `diff` mod det committede
`rendered.yaml`, se hvad der ændrer sig (image, plugin-pins, chart-interne
ting), installér, og skriv resultatet i logbogen. `--version` forhindrer ikke at
Helm henter tarballen; vil man rendere helt uden net, kan den lokale fil peges
direkte på i stedet for `jenkins/jenkins`, fx
`~/.cache/helm/repository/jenkins-5.9.68.tgz`.

---

## Trin 1 – Validér konfigurationen uden en klynge ✅ (oprindelig 2026-10-07; ny maskine 2026-12-05)

**Gør**

```bash
helm template jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > docs/bevis/fase-1/rendered.yaml
```

**Forventet:** ingen fejl, og en fil med ~700 linjer YAML.

**Hvorfor:** `helm template` er en tør kørsel. Den fanger fejl i values, før
noget rammer klyngen — fx plugin-konflikten, vi fandt her.

**Skriv:** `docs/bevis/fase-1/rendered.yaml`. Filen blev oprindeligt renderet
2026-10-07 med 706 linjer og igen 2026-10-11 med de pinnede tags. På
erstatningsmaskinen blev den genskabt 2026-12-05 med 710 linjer uden fejl.
Efter filtrering af Helm-testpoddens tilfældige navn var der ingen forskel fra
det tidligere render.

## Trin 2 – Opret admin-secret'en ✅ (2026-10-13)

**Gør**

```bash
kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
```

**Forventet:** `secret/jenkins-admin created`.

**Hvorfor:** chartet henter admin-brugeren fra denne secret
(`controller.admin.existingSecret` i `helm-values.yaml`), så passwordet aldrig
står i git. Det er samme mønster som opslagets sikkerhedskrav.

**Skriv:** notér i `docs/logbog.md` at secret'en er oprettet — men **ikke**
passwordet. Hent det frem sådan, når du skal logge ind:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo
```

Chartets egen NOTES foreslår en anden vej til samme værdi — den læser filen inde
i podden, som er den Secret, du netop projicerede ind. Værdien er den samme;
fordelen ved den første er, at den også virker, når Jenkins ikke kører:

```bash
kubectl exec -n jenkins svc/jenkins -c jenkins -- \
  /bin/cat /run/secrets/additional/chart-admin-password; echo
```

Vil du have et bevis for *at* secret'en findes, uden at trække værdien ud i
terminalen, viser denne kun nøglenavnene:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}'
```

**Hvad dette skridt ikke løser:** værdien ligger base64-kodet i k3s' datastore —
kodning, ikke kryptering, og `--secrets-encryption` er ikke slået til som
standard. Den er statisk, der er ingen revisionslog over hvem der læste den, og
oprettelsen er en manuel kommando, altså ikke noget git kan genskabe.

Konsekvensen dukker op i **trin 7**: `rollback.sh --delete-data` sletter
namespacet og dermed også Secret'en, så en genopbygning kræver, at dette skridt
køres igen — med et *nyt* password. "Miljøet kan genopbygges fra git" er derfor
sandt for alt undtagen credentials, og det er præcis den afgrænsning **fase 6**
(Vault) lukker: Vault som kilde med audit-log, og en `ExternalSecret` i git der
genskaber Secret'en efter en wipe, uden at chartet eller `existingSecret` ændrer
sig. Mønstret i fuld længde står i `docs/arkitektur.md` under
"Secrets: nu og i produktion".

## Trin 3 – Installér Jenkins ✅ (2026-10-13)

**Gør**

```bash
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
```

**Forventet:** `STATUS: deployed`. `REVISION` er 1 første gang — og højere, hvis
der lå en release i forvejen, for `upgrade --install` opdaterer hellere end at
fejle. Fik du `REVISION: 2`, er det altså ikke en fejl, men et tidligere forsøg:
`helm history jenkins -n jenkins` viser begge revisioner med chart-version.

**Hvorfor:** `upgrade --install` betyder "opret hvis den ikke findes, opdater
hvis den gør" — samme kommando kan køres igen og igen. Det er derfor,
konfigurationen kan leve i git.

**Skriv:**

```bash
helm status jenkins -n jenkins > docs/bevis/fase-1/helm-install.txt
```

Kørt 2026-10-13 med `REVISION: 2`; outputtet ligger i
`docs/bevis/fase-1/helm-install.txt`. `helm status jenkins -n jenkins` kan
supplere filen med den kanoniske status-visning.

## Trin 4 – Se podden blive klar ✅

**Gør**

```bash
kubectl get pods -n jenkins -w
```

Tryk `Ctrl-C`, når podden er `Running`.

**Forventet:** `jenkins-0` går gennem et par init-containere og ender som
`2/2 Running`. Det tager typisk 1–3 minutter. `Init:0/1` og
`PodInitializing` undervejs er helt normalt.

**Hvorfor:** Jenkins er et `StatefulSet`, ikke en almindelig Deployment. Det
giver podden et fast navn og en fast PVC, så jobs og historik overlever en
genstart — men det betyder også, at den starter langsommere end en simpel pod.

**Skriv:**

```bash
kubectl get pods -n jenkins > docs/bevis/fase-1/pods.txt
```

**Læs `AGE`-kolonnen.** Den siger, hvornår *podden* blev oprettet — ikke hvornår
releasen blev opdateret. `helm upgrade` uden `--wait` vender tilbage, før
rollout'en er færdig, så de to tal kan være vidt forskellige. Er `AGE` ældre end
den seneste revision i `helm history jenkins -n jenkins`, er der ikke rullet
noget ud. Det er *korrekt*, når values er uændrede — en upgrade uden ændringer
rører ikke podden, fordi pod-template og `checksum/config` er de samme — og et
advarselstegn, når de ikke er. Tjek hvad der faktisk kører:

```bash
kubectl get pod jenkins-0 -n jenkins \
  -o jsonpath='{.spec.containers[*].image}{"\n"}'
```

Står der `docker.io/jenkins/jenkins:2.580.1-jdk21`, kører podden det,
konfigurationen foreskriver. Står der `lts-jdk21`, er podden fra før pin'en, og
den skal rulles med `kubectl rollout restart statefulset/jenkins -n jenkins`.

**Udfald:** podden kører `docker.io/jenkins/jenkins:2.580.1-jdk21` og
`docker.io/kiwigrid/k8s-sidecar:2.11.2` — de samme to images, som
`rendered.yaml` foreskriver. `AGE 47h` er derfor ikke en forsinket rollout:
revision 1 og 2 havde identisk pod-template, fordi begge kørsler brugte de
pinnede values, og så havde StatefulSet'en intet at rulle ud. Det er
idempotensen fra afsnittet ovenfor bekræftet i virkeligheden.

## Trin 5 – Log ind i UI'et ✅ (2026-10-14)

**Gør:** hent passwordet (kommandoen fra trin 2), og åbn
<http://jenkins.lab.local> i browseren. Log ind med `admin` og passwordet.

Virker `lab.local` ikke (fx hvis `/etc/hosts` mangler posterne), så brug
port-forwarding i stedet:

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
# åbn derefter http://localhost:8080
```

**Forventet:** Jenkins' forside.

**Udfald:** logget ind med `admin` og passwordet fra trin 2. Det er den første
ende-til-ende-bekræftelse af kæden Secret → chartets default-JCasC → Security
Realm: brugeren kommer fra nøglen `jenkins-admin-user`, og passwordet fra
`jenkins-admin-password`. Havde JCasC fejlet ved opstart, ville login ikke være
muligt.

**Hvorfor:** `lab.local`-navnene kommer fra `/etc/hosts`, som `bootstrap.sh
--with-hosts` lagde ind. Port-forward er den samme vej ind, uden om ingressen —
god at kende, når ingressen driller.

## Trin 6 – Bekræft at konfigurationen kommer fra git ⬜

**Gør:** kig på forsiden af Jenkins. Under overskriften står der:

> Jenkins-laboratorium (k3s) – konfiguration hentet fra jenkins/casc/jenkins.yaml i git.

Den tekst findes kun i `jenkins/casc/jenkins.yaml`. Er den der, har JCasC læst
filen. Tag et skærmbillede.

**Forventet:** teksten står der, og der er ingen JCasC-fejl i loggen:

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller -c jenkins --tail=100 \
  > docs/bevis/fase-1/jcasc-logs.txt
grep -i 'error\|exception' docs/bevis/fase-1/jcasc-logs.txt | head
```

`-c jenkins` er nødvendig: podden har to containere, og uden den svarer kubectl
`a container name must be specified for pod jenkins-0, choose one of: [jenkins
config-reload]`. Sidecar'ens log er separat og er den, man kigger i, når en
*reload* driller frem for opstart:

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller -c config-reload --tail=50
```

Vil du se kæden uden om UI'et, kan du følge teksten hele vejen: den står i
`jenkins/casc/jenkins.yaml` (git), ligger i ConfigMap'en `jenkins-jenkins-config-lab.yaml`,
og ender som fil i podden på `/var/jenkins_home/casc_configs/lab.yaml.yaml`:

```bash
kubectl exec -n jenkins jenkins-0 -c jenkins -- \
  grep -n systemMessage /var/jenkins_home/casc_configs/lab.yaml.yaml
```

**Hvorfor:** det er forskellen på at *have* en konfigurationsfil og at
*bruge* den. Beviset er, at teksten fra git dukker op i det kørende system.

**Skriv:** skærmbillede i `docs/bevis/fase-1/` + log-filen.

## Trin 7 – Bevis: genopstå fra git alene ⬜

**Gør**

```bash
./lab/jenkins/rollback.sh --delete-data      # fjerner release OG Jenkins-hjem
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
kubectl get pods -n jenkins -w
```

**Forventet:** Jenkins kommer op igen med samme konfiguration. Da Jenkins-hjemmet
blev slettet, er der ingen jobs tilbage — det, der kommer op, kommer udelukkende
fra git.

**Hvorfor:** det er selve definitionen på JCasC. Kan systemet genopstå uden
menneskelige indgreb i UI'et, er konfigurationen virkelig kode. Samtidig afprøver
du fasens rollback, som Definition of Done kræver.

**Skriv:** notér resultatet i logbogen.

## Trin 8 – Luk fasen ⬜

**Gør**

1. Svar kort på forståelsesspørgsmålene nedenfor med egne ord, og læg den
   uddybende viden i `docs/referencer/`.
2. Skriv en linje i `docs/logbog.md` om hvad der blev gjort og hvorfor.
3. Sæt status i `PLAN.md` for Fase 1 til `færdig`.
4. Commit: `git commit -m "fase 1: Jenkins kører med JCasC fra git"`

**Hvorfor:** fasen er ikke dokumenteret, fordi den virker — den er dokumenteret,
når nogen kan læse bagefter hvad der blev gjort, hvorfor, og hvordan det blev
bevist.

---

## Forståelsesspørgsmål

Svar herunder, med egne ord, uden at slå op først.

1. Hvilke dele af Jenkins kan JCasC konfigurere, og hvilke kan det ikke?
   >
2. Hvad sker der ved opstart, hvis JCasC-YAML'en er ugyldig?
   >
3. Hvordan fandt vi plugin-konflikten i trin 1, og hvorfor havde det været
   sværere at finde uden `helm template`?
   >
4. Hvorfor har controlleren `numExecutors: 0`?
   >
5. Hvorfor står admin-password i en Secret og ikke i `helm-values.yaml`?
   >
6. Hvad betyder det, at vi bevidst *ikke* sætter `numExecutors` og
   `securityRealm` i `jenkins.yaml`?
   >

## Læs om det

- JCasC-plugin: <https://plugins.jenkins.io/configuration-as-code/>
- JCasC-dokumentation og demoer:
  <https://github.com/jenkinsci/configuration-as-code-plugin>
- JCasC-eksempler — den mappe chartets NOTES peger på:
  <https://github.com/jenkinsci/configuration-as-code-plugin/tree/master/demos>
- Jenkins-sikkerhed, hvor security realm og authorization strategy er forklaret:
  <https://www.jenkins.io/doc/book/security/>
- **På din egen kørende Jenkins:**
  `https://jenkins.lab.local/configuration-as-code/reference` viser *alle*
  felter, netop din version understøtter. Det er den autoritative opslagsbog, når
  du skal skrive JCasC.
- Jenkins Helm chart: <https://github.com/jenkinsci/helm-charts>
- Kubernetes-plugin (agent-pods): <https://plugins.jenkins.io/kubernetes/>
