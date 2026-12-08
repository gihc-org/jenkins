# StatefulSet, PVC og ingress

**Gælder for:** Jenkins controller `2.580.1-jdk21` og k3s' `local-path`
provisioner.

## Podden bliver klar: StatefulSet, ikke Deployment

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

## Ind i UI'et: to veje til samme pod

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

## Relateret

- [Jenkins-arkitektur og inputfiler](jenkins-arkitektur-og-inputfiler.md)
- [Lærebog: trin 4 – Verificér podden](../laerebog/fase-1/04-verificer-pod.md)
- [Lærebog: trin 5 – Log ind](../laerebog/fase-1/05-log-ind.md)
