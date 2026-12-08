# Komponenter og inputfiler

Tilbage til [Fase 1](../index.md).

> **Midlertidig placering:** Dette er teoriindhold, som blev flyttet mekanisk ud
> af det tidligere samlede faseark. I et senere migreringstrin flyttes det til
> `docs/teori/` og opdeles efter emne.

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

## Relateret

- [Trinmekanik](trin-mekanik.md)
- [Bevis og idempotens](bevis-og-idempotens.md)
