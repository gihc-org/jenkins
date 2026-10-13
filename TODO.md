# TODO — indgang for en ny session

Status står ét sted: i [`PLAN.md`](PLAN.md) under "Hvor er vi nu", og de
præcise skridt står i `docs/faser/fase-1.md`. Denne fil gentager det ikke — den
er indgangen, så en ny session kan komme i gang på et minut.

## Næste skridt

**Først:** bekræft at podden kører det pinnede image —
`kubectl get pod jenkins-0 -n jenkins -o jsonpath='{.spec.containers[*].image}'`.
Den er `2/2 Running`, men `AGE 47h` skal holdes op mod `helm history jenkins -n
jenkins`; se noten i trin 4.
**Fase 1, trin 5:** log ind på <http://jenkins.lab.local> med `admin` og
passwordet fra trin 2.

Besluttet 2026-10-11: `controller.image.tag` er pinnet til `2.580.1-jdk21`
(nyeste LTS = chartets `appVersion`) og agent-imaget tilsvarende. Tilbage som
flydende akse: plugin-versionerne. Se "Idempotens" i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

Begge står med kommandoer og forventet output i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

## Fælder, som en ny session skal kende

- `kubectl get pods -n jenkins` siger *"No resources found"*, indtil trin 3 er
  kørt. `lab/k3s/bootstrap.sh` opretter kun namespaces — den installerer ikke
  Jenkins.
- `kubectl get pods -n jenkins -w` blokerer, indtil du trykker `Ctrl-C`. Det er
  en watch, ikke en fejl.
- Credentials-blokken i `jenkins/casc/jenkins.yaml` er bevidst kommenteret ud.
  Den refererer `${REGISTRY_PASSWORD}` og skal først aktiveres i Fase 3;
  aktiverer man den nu, fejler JCasC ved opstart.
- `lab/k3s/rollback.sh --keep-k3s` bevarer klyngen, men sletter stadig
  lab-namespaces — og dermed Helm-releasen, fordi release-tilstanden bor i
  namespacet. Vil man kun fjerne Jenkins, er det `lab/jenkins/rollback.sh`.
- Commits GPG-signeres. `~/.gnupg/gpg-agent.conf` holder nøglen låst op i otte
  timer; baggrunden står i noten i `~/projects/maskine/`.
- **Konfiguration er input, kørslen er beviset.** Nye beviser lægges i
  `docs/bevis/fase-N/`.
- `docs/bevis/fase-1/rendered.yaml` er ikke byte-stabil: `helm test`-poddens navn
  får fire tilfældige tegn ved hver render, så en ny `helm template` giver
  altid én ændret linje i `git diff`. Filtrér den linje væk (kommandoen står i
  `docs/faser/fase-1.md`), før du konkluderer at noget reelt er ændret.
- Maskinen har kun en **JRE** (`openjdk-21-jre`), ikke en JDK — der er ingen
  `javac`, og `mvn` er heller ikke installeret. Fase 2's `mvn -f tests/pom.xml
  test` kræver `sudo apt install openjdk-21-jdk-headless maven` først. Java i
  klyngen kommer fra image-taggene og er upåvirket af maskinens Java; se
  "Java: tre runtimes, tre steder" i `docs/arkitektur.md`.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md` og `docs/faser/fase-1.md`.
> Vi er i gang med Fase 1: et kørende Jenkins i k3s, konfigureret fra git med
> JCasC.*
>
> *Status: Fase 0 er færdig. Trin 1 i Fase 1 er afkrydset — `helm template`
> validerer rent, efter at have fanget en plugin-konflikt i `additionalPlugins`.
> Næste skridt er trin 2: opret `jenkins-admin`-secret'en, derefter trin 3:
> `helm upgrade --install`.*
>
> *Arbejdsformen: ét skridt ad gangen. Hvert skridt har Gør / Forventet /
> Hvorfor / Skriv. Beviset for et skridt er kørslen, ikke konfigurationen, og
> det lægges i `docs/bevis/fase-N/`. Skriv en linje i `docs/logbog.md` om hvad
> der blev gjort og hvorfor.*
>
> *Klyngen er en enkelt-node k3s på denne maskine. Control plane kører som
> host-processer i `/usr/local/bin/k3s server`, ikke som pods — se
> `docs/arkitektur.md`. Der er ingen Docker-daemon; image-builds sker senere
> med Kaniko i pods.*
>
> *Arbejd på `trunk`. Tjek `git status` først — træet skal være rent, før vi går
> videre."*
