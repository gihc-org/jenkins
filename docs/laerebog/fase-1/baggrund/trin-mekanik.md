# Trinmekanik

Tilbage til [Fase 1](../index.md).

> **Midlertidig placering:** Dette er teoriindhold, som blev flyttet mekanisk ud
> af det tidligere samlede faseark. I et senere migreringstrin flyttes det til
> `docs/teori/` og opdeles efter emne.

## Sådan læser du trinnene

Hvert trin har fire dele, og de betyder hver sit:

- **Gør** – den ene kommando, der flytter noget.
- **Forventet** – hvordan du ser, at det gik godt, uden at slå op.
- **Hvorfor** – hvad skridtet gør for fasen, og hvad der går galt uden det.
- **Skriv** – den fil i `docs/bevis/fase-1/`, der gør kørslen efterprøvelig
  bagefter.

Nedenfor følger mekanikken bag hvert trin i samme rækkefølge: hvad der egentlig
sker i klyngen, og hvorfor skridtet er nødvendigt.

## Trin 1 – `helm template`: oversæt uden at installere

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

## Trin 2 – `kubectl create secret`: credentials ud af git

Ét API-kald, der gemmer to nøgler i namespacet `jenkins`. `--from-literal`
betyder, at værdien står på kommandolinjen, mens den oprettes, og base64 i
objektet er **kodning, ikke kryptering**. Pointen er ikke kryptografien, men at
passwordet ikke ligger i git: `helm-values.yaml` refererer kun secret'ens *navn*
via `controller.admin.existingSecret`, og chartet læser værdien ind i Jenkins
ved opstart.

Det er samme mønster, fase 6 gentager med Vault — og grunden til, at logbogen
kun nævner at secret'en *findes*, ikke hvad den indeholder.

## Trin 3 – `helm upgrade --install`: nu rammer det klyngen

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

## Trin 4 – podden bliver klar: StatefulSet, ikke Deployment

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

## Trin 5 – ind i UI'et: to veje til samme pod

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

## Trin 6 – beviset: konfigurationen kommer fra git

Her mødes de to lag. Jenkins har læst `/var/jenkins_home/casc_configs` —
indholdet af `jenkins/casc/jenkins.yaml`, pakket i en ConfigMap i trin 1 og lagt
på plads i trin 4. Systembeskeden findes kun i den fil, så hvis teksten står på
forsiden, er filen både læst og anvendt af det kørende system.

Log-tjekket er det svage bevis; at *mangle* fejl beviser ikke, at noget virker.
Teksten i UI'et er det stærke, fordi den kun kan komme fra git. Og fordi
`config-reload`-sidecar'en poster til `/reload-configuration-as-code/`, virker
det også uden pod-genstart: retter man `jenkins.yaml`, er det nok at køre trin 3
igen og vente et øjeblik.

## Trin 7 – genopstå fra git alene

`rollback.sh --delete-data` fjerner Helm-releasen *og* PVC'en — altså
Jenkins-hjemmet med jobs, builds og historik. Derefter kører man præcis samme
`helm upgrade --install` som i trin 3, og det, der kommer op, kan ikke komme
andre steder fra end git: der er ingen gammel `JENKINS_HOME` tilbage at arve
fra.

Det er testen af hele fasens præmis. Så længe der lå data i PVC'en, kunne man
ikke vide, om konfigurationen kom fra filerne eller fra tidligere klik i UI'et.
Øvelsen er destruktiv, så den kræver `--dry-run` først og et bevidst valg om, at
der ikke er noget at tabe i laboratoriet.

## Trin 8 – luk fasen

Forståelsesspørgsmålene er ikke en formssag: de korte svar bevarer den
personlige genkaldelse, mens referencerne rummer den uddybende forklaring.
Logbogen svarer på *hvad og hvorfor*, `PLAN.md` holder status, og commit'en gør
fasen efterprøvelig i historikken.

## Relateret

- [Komponenter og inputfiler](overblik.md)
- [Bevis og idempotens](bevis-og-idempotens.md)
