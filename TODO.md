# TODO — indgang for en ny session

Den autoritative status står i [`PLAN.md`](PLAN.md) under "Hvor er vi nu".
Forudsætningerne står i [`README.md`](README.md), og teori og skridt står i
`docs/faser/fase-0.md` og `docs/faser/fase-1.md`. Denne fil er indgangen, så en
ny session kan komme i gang på et minut.

## Næste skridt

**Fase 0, sidste runtime-kontrol:** Erstatningsmaskinen er bootstrappet, og
beviset ligger i `docs/bevis/fase-0/`. Kør rollback-scriptet som dry-run:

```bash
./lab/k3s/rollback.sh --dry-run
```

Gem outputtet i `docs/bevis/fase-0/rollback-dryrun.txt`. Svar derefter på
selvtesten i fasearket, før Fase 1 genoptages fra trin 1. Admin-secret,
Helm-release, PVC og Jenkins-data findes kun på den gamle maskine og skal ikke
forventes på den nye.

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
- Fase 0's runtime er genopbygget og bevist på den nye maskine. Kun
  rollback-dry-run og selvtest mangler for formel lukning.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md`, `README.md`,
> `docs/faser/fase-0.md` og derefter `docs/faser/fase-1.md`, før du ændrer
> noget. Tjek først `git status`, arbejd på `trunk`, og start kun med et rent
> arbejdstræ.*
>
> *Aktuel status: Projektet kører nu på en erstatningsmaskine med Debian 13,
> x86_64 og 3,7 GiB RAM. Fase 0 er genopbygget med k3s/kubectl v1.37.3, Helm
> v3.22.1, en Ready node, fungerende systempods, fem namespaces, kubeconfig og
> `*.lab.local` i `/etc/hosts`. Beviset ligger i `docs/bevis/fase-0/`.*
>
> *Næste opgave er Fase 0's sidste runtime-kontrol: Kør
> `./lab/k3s/rollback.sh --dry-run`, vis outputtet, og gem det uændret i
> `docs/bevis/fase-0/rollback-dryrun.txt`. Dry-run må ikke ændre klyngen.
> Spørg om lov, før nogen form for rigtig rollback køres. Derefter præsenteres
> selvtest-spørgsmålene i fasearket; ejeren svarer selv og med egne ord. Opdatér
> først PLAN.md til Fase 0 færdig, når både dry-run-bevis, selvtest, logbog og
> commit er på plads.*
>
> *Fase 1 skal derefter startes fra trin 1, ikke trin 6. Den oprindelige maskine
> nåede trin 1–5 med chart 5.9.68, controller `2.580.1-jdk21` og agent
> `3385.vf1123fb_515da_-1-jdk21`, men erstatningsmaskinen har endnu ingen
> Jenkins-secret, PVC eller Helm-release. Gamle Fase 1-beviser er historiske og
> skal genskabes. Det samme gælder `rendered.yaml`, som også kan ændre én linje
> på grund af det tilfældige navn på Helm-testpodden.*
>
> *Arbejdsformen er ét skridt ad gangen. Hvert faseark starter med Teori om
> komponenterne og deres samspil, derefter følger Gør / Forventet / Hvorfor /
> Skriv. Kørslen er beviset, ikke konfigurationen. Læg nyt output i
> `docs/bevis/fase-N/`, skriv en kort linje i `docs/logbog.md`, og commit med
> fasepræfiks. `.githooks/commit-msg` tilføjer traileren
> `Assisted-by: Codex (deepseek-flash)`.*
>
> *Maskinen har begrænset RAM. Tjek `free -h`, luk tunge programmer før Jenkins,
> og juster ikke ressourcer uden at forklare konsekvenserne. Der er ingen
> Docker-daemon; image-builds skal senere ske med Kaniko eller BuildKit i pods.*
>
> *Agentens sandkasse kan ikke nå k3s-API'et på `127.0.0.1:6443` eller internettet
> som standard. Brug læsende klyngekommandoer med midlertidig adgang, eller lad
> ejeren køre dem i sin terminal og give output videre."*
