# Helm-chart og release

**Gælder for:** Jenkins Helm-chart `5.9.68`.

## `helm template`: oversæt uden at installere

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

## `helm upgrade --install`: nu rammer det klyngen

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

- [Jenkins-arkitektur og inputfiler](jenkins-arkitektur-og-inputfiler.md)
- [Bevis og genopbygning fra git](bevis-og-genopbygning.md)
