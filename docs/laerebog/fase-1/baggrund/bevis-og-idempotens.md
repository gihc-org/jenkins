# Bevis og idempotens

Tilbage til [Fase 1](../index.md).

> **Midlertidig placering:** Dette er teoriindhold, som blev flyttet mekanisk ud
> af det tidligere samlede faseark. I et senere migreringstrin flyttes det til
> `docs/teori/` og opdeles efter emne.

## Sådan læser du `docs/bevis/fase-1/rendered.yaml`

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

## Sådan læser du Helm-chartets NOTES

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

## Idempotens: hvorfor `--version` og en fast tag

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

## Relateret

- [Komponenter og inputfiler](overblik.md)
- [Trinmekanik](trin-mekanik.md)
