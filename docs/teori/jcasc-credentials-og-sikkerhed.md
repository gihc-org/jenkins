# JCasC, credentials og sikkerhedsrealm

**Gælder for:** Jenkins chart `5.9.68` og JCasC-plugin fra samme chart.

## Credentials ud af git

Trin 2 gemmer to nøgler i namespacet `jenkins`. `--from-literal` betyder, at
værdien står på kommandolinjen, mens den oprettes, og base64 i objektet er
**kodning, ikke kryptering**. Pointen er ikke kryptografien, men at passwordet
ikke ligger i git: `helm-values.yaml` refererer kun secret'ens *navn* via
`controller.admin.existingSecret`, og chartet læser værdien ind i Jenkins ved
opstart.

Det er samme mønster, fase 6 gentager med Vault — og grunden til, at logbogen
kun nævner at secret'en *findes*, ikke hvad den indeholder.

## Beviset: konfigurationen kommer fra git

Her mødes de to lag. Jenkins har læst `/var/jenkins_home/casc_configs` —
indholdet af `jenkins/casc/jenkins.yaml`, pakket i en ConfigMap i trin 1 og lagt
på plads i trin 4. Systembeskeden findes kun i den fil, så hvis teksten står på
forsiden, er filen både læst og anvendt af det kørende system.

Log-tjekket er det svage bevis; at *mangle* fejl beviser ikke, at noget virker.
Teksten i UI'et er det stærke, fordi den kun kan komme fra git. Og fordi
`config-reload`-sidecar'en poster til `/reload-configuration-as-code/`, virker
det også uden pod-genstart: retter man `jenkins.yaml`, er det nok at køre trin 3
igen og vente et øjeblik.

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

## Relateret

- [Lærebog: trin 2 – Opret admin-secret](../laerebog/fase-1/02-opret-admin-secret.md)
- [Lærebog: trin 6 – Verificér JCasC](../laerebog/fase-1/06-verificer-jcasc.md)
- [Arkitektur: secrets nu og i produktion](../arkitektur.md#secrets-nu-og-i-produktion)
