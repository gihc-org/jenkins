# TODO — indgang for en ny session

Den autoritative status står i [`PLAN.md`](PLAN.md) under "Hvor er vi nu".
Teori og de præcise skridt står i `docs/faser/fase-1.md`. Denne fil er
indgangen, så en ny session kan komme i gang på et minut.

## Næste skridt

**Fase 1, trin 6:** bekræft at konfigurationen kommer fra git — systembeskeden
står på forsiden af <http://jenkins.lab.local>, og loggen hentes med
`kubectl logs … -c jenkins` (husk `-c`, podden har to containere). Gem
skærmbillede og `docs/bevis/fase-1/jcasc-logs.txt`.
**Derefter trin 7:** `./lab/jenkins/rollback.sh --delete-data` efterfulgt af
`helm upgrade --install` igen — beviset for at miljøet kan genopstå fra git
alene.

Besluttet 2026-10-11: `controller.image.tag` er pinnet til `2.580.1-jdk21`
(nyeste LTS = chartets `appVersion`) og agent-imaget tilsvarende. Tilbage som
flydende akse: plugin-versionerne. Se "Idempotens" i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

Trin 1–5 er afkrydset, og alle kommandoer står med forventet output i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

## Fælder, som en ny session skal kende

- `lab/k3s/bootstrap.sh` opretter kun namespaces — den installerer ikke Jenkins.
  Før trin 3 svarede `kubectl get pods -n jenkins` derfor *"No resources
  found"*.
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
- **Agentens shell har ingen netadgang som standard.** Sandkassen afviser al
  netværkstrafik, også loopback til k3s-API'et på `127.0.0.1:6443`, og
  godkendelser pr. kommando overlever ikke mellem ture. Enten kører ejeren
  klynge-kommandoerne selv, eller netadgang slås til med
  `[sandbox_workspace_write] network_access = true` i `~/.codex/config.toml`
  (og `web_search = "live"` for websøgning). Opskriften står i `AGENTS.md`
  under "Environment facts".
- Fase 0's miljø er gennemført, men fasearket er ikke formelt lukket:
  `docs/bevis/fase-0/`, rollback-dry-run og selvtest-svar mangler stadig.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md` og `docs/faser/fase-1.md`.
> Vi er i gang med Fase 1: et kørende Jenkins i k3s, konfigureret fra git med
> JCasC.*
>
> *Status: Fase 0 er gennemført i praksis, men mangler bevaret bevis,
> rollback-dry-run og selvtest. Trin 1–5 i Fase 1 er afkrydset. Chart-version og
> image-tags er pinnede (`--version 5.9.68`, controller `2.580.1-jdk21`, agent
> `3385.vf1123fb_515da_-1-jdk21`), `jenkins-admin`-secret'en er oprettet,
> releasen er `STATUS: deployed`, podden kører `2/2` på det pinnede image, og
> login i UI'et virker. Næste skridt er trin 6: bekræft at konfigurationen
> kommer fra git — systembeskeden på forsiden plus log-filen
> `docs/bevis/fase-1/jcasc-logs.txt` — derefter trin 7 (genopstå fra git med
> `rollback.sh --delete-data`) og trin 8 (luk fasen: selvtest, logbog, commit).*
>
> *Arbejdsformen: hvert faseark starter med Teori om fasens komponenter og
> deres samspil. Derefter tages ét skridt ad gangen med Gør / Forventet /
> Hvorfor / Skriv. Beviset for et skridt er kørslen, ikke konfigurationen, og
> det lægges i `docs/bevis/fase-N/`. Skriv en linje i `docs/logbog.md` om hvad
> der blev gjort og hvorfor.*
>
> *Praktisk: agentens shell har som standard ingen netadgang, så den kan ikke
> selv nå k3s-API'et på `127.0.0.1:6443` eller hente fra nettet. Enten kører jeg
> klynge-kommandoerne i min egen terminal og giver output videre, eller jeg slår
> netadgang til med `[sandbox_workspace_write] network_access = true` i
> `~/.codex/config.toml`; se `AGENTS.md` under "Environment facts".*
>
> *Klyngen er en enkelt-node k3s på denne maskine. Control plane kører som
> host-processer i `/usr/local/bin/k3s server`, ikke som pods — se
> `docs/arkitektur.md`. Der er ingen Docker-daemon; image-builds sker senere
> med Kaniko i pods.*
>
> *Arbejd på `trunk`. Tjek `git status` først — træet skal være rent, før vi går
> videre."*
