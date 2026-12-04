# TODO — indgang for en ny session

Den autoritative status står i [`PLAN.md`](PLAN.md) under "Hvor er vi nu".
Forudsætningerne står i [`README.md`](README.md), og teori og skridt står i
`docs/faser/fase-0.md` og `docs/faser/fase-1.md`. Denne fil er indgangen, så en
ny session kan komme i gang på et minut.

## Næste skridt

**Ny maskine:** Installationen er flyttet fra den oprindelige laptop. Kør
“Forudsætninger og ny maskine” i [`README.md`](README.md), installér `kubectl`,
og kør derefter:

```bash
git config core.hooksPath .githooks
./lab/k3s/bootstrap.sh --with-hosts
kubectl get nodes
kubectl get pods -A
```

Først når noden er `Ready`, og `~/.kube/config` findes, genskabes Fase 1 fra
trin 1. Admin-secret, Helm-release, PVC og Jenkins-data findes kun på den gamle
maskine og skal ikke forventes på den nye.

Besluttet 2026-10-11: `controller.image.tag` er pinnet til `2.580.1-jdk21`
(nyeste LTS = chartets `appVersion`) og agent-imaget tilsvarende. Tilbage som
flydende akse: plugin-versionerne. Se "Idempotens" i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

Trin 1–5 er historisk afkrydset på den oprindelige maskine. Kommandoerne står
med forventet output i [`docs/faser/fase-1.md`](docs/faser/fase-1.md), men
beviserne skal genskabes på den nye maskine.

## Fælder, som en ny session skal kende

- `lab/k3s/bootstrap.sh` installerer k3s og Helm og opretter namespaces, men
  ikke Jenkins. Det kræver `kubectl` og `curl`; scriptet stopper nu, hvis en af
  dem mangler.
- `~/.kube/config` er host-lokal og oprettes af bootstrap ud fra den nye k3s.
  Kopiér den ikke fra den gamle maskine.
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
- Maskinen har en **JRE**, men ingen `javac` eller Maven. Fase 2's
  `mvn -f tests/pom.xml test` kræver derfor
  `sudo apt install openjdk-21-jdk-headless maven`. Java i klyngen kommer fra
  image-taggene og er upåvirket af maskinens Java; se "Java: tre runtimes, tre
  steder" i `docs/arkitektur.md`.
- **Agentens shell har ingen netadgang som standard.** Sandkassen afviser al
  netværkstrafik, også loopback til k3s-API'et på `127.0.0.1:6443`, og
  godkendelser pr. kommando overlever ikke mellem ture. Enten kører ejeren
  klynge-kommandoerne selv, eller netadgang slås til med
  `[sandbox_workspace_write] network_access = true` i `~/.codex/config.toml`
  (og `web_search = "live"` for websøgning). Opskriften står i `AGENTS.md`
  under "Environment facts".
- Fase 0 skal gennemføres på den nye maskine. Den oprindelige kørsel er historik
  og blev aldrig formelt lukket med bevis, rollback-dry-run og selvtest.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md` og `docs/faser/fase-1.md`.
> Projektet er flyttet til en ny laptop, som endnu ikke har k3s, kubectl, Helm
> eller kubeconfig. Vi skal først genskabe Fase 0 og derefter Fase 1.*
>
> *Status: Den oprindelige maskine nåede Fase 1, trin 1–5, med pinnede
> chart/image-versioner og et kørende Jenkins. Den nye maskine har ingen af
> delene. Første opgave er at installere `kubectl`, køre
> `./lab/k3s/bootstrap.sh --with-hosts` og bekræfte node, systempods og
> `~/.kube/config`. Derefter gentages Fase 1 fra trin 1; secret, PVC og release
> skal oprettes på ny.*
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
