# TODO — indgang for en ny session

Den autoritative status står i [`PLAN.md`](PLAN.md) under "Hvor er vi nu".
Forudsætningerne står i [`README.md`](README.md). Fase 0 og Fase 1's
læringsstier og trinsider ligger i `docs/laerebog/`, og teorien ligger i
`docs/teori/`. Opgaver, fejlfinding og opslagsdata ligger i `docs/howto/`,
`docs/runbooks/` og `docs/reference/`. Dokumentationens målform står i
[ADR 0001](docs/beslutninger/0001-mdbook-dokumentationsmodel.md). Denne fil er
indgangen, så en ny session kan komme i gang på et minut.

## Næste skridt

**Dokumentationsplatform, migrering 9:** Arbejd på branchen
`docs/mdbook-omstrukturering`, og følg
[ADR 0001](docs/beslutninger/0001-mdbook-dokumentationsmodel.md). mdBook-skelettet,
læringsstien, teorien, how-to, runbooks og referencekapitlet er bygget og
verificeret. Næste trin er at flytte logbogen til historik, kontrollere
arkitekturvalgene som ADR'er og derefter afslutte med CI/linkkontrol.

Når mdBook-grundlaget er stabilt, genoptages **Fase 1, trin 2** i
[`docs/laerebog/fase-1/02-opret-admin-secret.md`](docs/laerebog/fase-1/02-opret-admin-secret.md):
opret den throwaway
`jenkins-admin`-secret. Admin-secret, Helm-release, PVC og Jenkins-data findes
kun på den gamle maskine og skal ikke forventes på den nye.

Besluttet 2026-10-11: `controller.image.tag` er pinnet til `2.580.1-jdk21`
(nyeste LTS = chartets `appVersion`) og agent-imaget tilsvarende. Tilbage som
flydende akse: plugin-versionerne. Se "Idempotens" i
[`docs/laerebog/fase-1/baggrund/bevis-og-idempotens.md`](docs/laerebog/fase-1/baggrund/bevis-og-idempotens.md).

Trin 1–5 er historisk afkrydset på den oprindelige maskine. Kommandoerne står
med forventet output i [`docs/laerebog/fase-1/`](docs/laerebog/fase-1/), men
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
  `docs/laerebog/fase-1/baggrund/bevis-og-idempotens.md`), før du konkluderer
  at noget reelt er ændret.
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
- Fase 0 er formelt lukket på den nye maskine. Fase 1, trin 1 er genskabt her;
  dokumentationsomstruktureringen pauses før trin 2, så lærebogens næste trin
  ikke skrives ind i den gamle blandede dokumentstruktur.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md`, `README.md`,
> `docs/beslutninger/0001-mdbook-dokumentationsmodel.md`,
> `docs/laerebog/fase-0/index.md`, `docs/laerebog/fase-1/index.md`,
> `docs/teori/index.md`, `docs/howto/index.md`, `docs/runbooks/index.md` og
> `docs/reference/index.md`, før du ændrer noget. Tjek først `git status`,
> arbejd på `docs/mdbook-omstrukturering`, og start kun med et rent arbejdstræ.*
>
> *Aktuel status: Projektet kører på en erstatningsmaskine med Debian 13,
> x86_64 og 3,7 GiB RAM. Fase 0 er færdig med k3s/kubectl v1.37.3, Helm
> v3.22.1, en Ready node, fungerende systempods, fem namespaces, kubeconfig,
> `*.lab.local` i `/etc/hosts`, bevaret rollback-dry-run og besvarede
> forståelsesspørgsmål. Beviset ligger i `docs/bevis/fase-0/`, og de uddybende
> svar ligger i `docs/teori/`.*
>
> *Næste opgave er niende trin af mdBook-migreringen: flyt logbogen til
> `docs/historik/` og afslut arkitekturvalgene som ADR'er. Flyt og omskriv i
> små, kontrollerede skridt, så hver oplysning fortsat har ét kanonisk hjem.
> Følg migreringsplanen i ADR 0001 ét trin ad gangen. Efter
> dokumentationsgrundlaget genoptages Fase 1, trin 2: opret en throwaway
> `jenkins-admin`-secret i namespacet `jenkins`. Kontrollér først, at
> namespacet findes, og at secret'en ikke allerede er oprettet. Gem kun bevis
> for navnene på secret'ens nøgler, aldrig passwordværdien. Spørg om lov, før
> nogen form for rigtig rollback køres.*
>
> *Fase 1 fortsætter ved trin 2 efter dokumentationsmigreringen, ikke trin 6.
> Den oprindelige maskine nåede trin 1–5 med chart 5.9.68, controller
> `2.580.1-jdk21` og agent
> `3385.vf1123fb_515da_-1-jdk21`, men erstatningsmaskinen har endnu ingen
> Jenkins-secret, PVC eller Helm-release. Gamle Fase 1-beviser er historiske og
> skal genskabes. Det samme gælder `rendered.yaml`, som også kan ændre én linje
> på grund af det tilfældige navn på Helm-testpodden.*
>
> *Arbejdsformen er ét skridt ad gangen. Læringsforløbet bruger Gør / Forventet
> / Hvorfor / Skriv, mens den uddybende teori ligger i selvstændige kapitler.
> Kørslen er beviset, ikke konfigurationen. Læg nyt output i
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
