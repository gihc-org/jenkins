# Jenkins & Kubernetes-laboratorium

Dette repo er mit lærings- og referenceprojekt til rollen som DevOps Operations
Engineer / SRE med fokus på Jenkins as a Service (JaaS). Jeg bruger
laboratoriet til at øve, dokumentere og slå løsninger op i et lille, realistisk
**k3s**-baseret setup.

Projektet tager udgangspunkt i jobopslaget i [`Opslag`](Opslag) og CV'et i
[`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml).
Jobopslaget er den faglige kravbaseline, og CV'et viser udgangspunktet.

## Hvad er i repoet

| Fil | Indhold |
| --- | --- |
| [`TODO.md`](TODO.md) | Indgang for en ny session: næste skridt, fælder og en start-prompt. **Start her.** |
| [`PLAN.md`](PLAN.md) | Overblik: mål, status, fase-tabel og kravmapping fra opslaget. |
| [`book.toml`](book.toml) | mdBook-konfiguration og indgang til dokumentationsbogen. |
| [`scripts/check-docs.sh`](scripts/check-docs.sh) | Lokal build- og linkkontrol af dokumentationen. |
| [`.github/workflows/docs.yml`](.github/workflows/docs.yml) | GitHub Actions-workflow til dokumentationskontrol. |
| [`docs/laerebog/`](docs/laerebog) | Læringsstien med faseoversigter og selvstændige trinsider. |
| [`docs/teori/`](docs/teori) | Emneopdelt teori om k3s, Jenkins, Helm, JCasC og kørselsbevis. |
| [`docs/howto/`](docs/howto) | Målrettede og genbrugelige opgaveinstruktioner. |
| [`docs/runbooks/`](docs/runbooks) | Symptomdrevne diagnose- og recoveryprocedurer. |
| [`docs/reference/`](docs/reference) | Versioner, images, namespaces og endepunkter til opslag. |
| [`docs/historik/`](docs/historik) | Logbog og historiske hændelser. |
| [`docs/faser/`](docs/faser) | Kompatibilitetsstier for de tidligere samlede faseark. |
| [`docs/referencer/`](docs/referencer) | Kompatibilitetsstier for de tidligere referenceartikler. |
| [`docs/beslutninger/`](docs/beslutninger) | Arkitekturbeslutninger, alternativer og begrundelser. |
| [`AGENTS.md`](AGENTS.md) | Instruktioner til coding agents, der arbejder i dette repo. |
| [`Opslag`](Opslag) | Jobopslaget (kilde). |
| [`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml) | CV (kilde). |

De to kildefiler er offentligt tilgængelige og versioneres derfor sammen med
repoet. Det gør kravmappingen og erfaringsgrundlaget efterprøveligt og gør det
muligt at genskabe projektets udgangspunkt fra git.

## Dokumentationsbogen

Dokumentationen bygges med mdBook fra [`docs/`](docs), og navigationen styres af
[`docs/SUMMARY.md`](docs/SUMMARY.md). Bogen er under omstrukturering; den
nuværende model og migreringsplanen står i
[ADR 0001](docs/beslutninger/0001-mdbook-dokumentationsmodel.md).

```bash
./scripts/check-docs.sh
mdbook serve --open
```

`check-docs.sh` bygger bogen og kontrollerer både Markdown-kilder og genererede
HTML-links. Genereret output ligger i `book/` og versioneres ikke. GitHub
Actions kører samme kontrol ved push og pull request.

## Kerneidé

Vi kører Jenkins i **k3s** på denne maskine og bygger trinvist de kompetencer
op, opslaget efterspørger: JCasC, Groovy shared libraries, dynamiske
Kubernetes-agenter, container-images, Git/GitHub-integration, kvalitetsgates,
secrets-håndtering og – ikke mindst – fejlfinding på en platform, der er i
drift ("You build it, you run it").

Alt, hvad der bygges, versioneres i git. Det giver et referenceværk, hvor
arkitektur, konfiguration, fejlfinding og kørselsbevis kan genfindes og
genbruges i det daglige arbejde.

## Forudsætninger og ny maskine

Repoet indeholder projektets konfiguration, men ikke klynge-, Helm- eller
Jenkins-tilstand. Efter et maskinskifte skal miljøet derfor opbygges igen, og
`~/.kube/config` skal genskabes lokalt. Den må ikke kopieres fra en anden maskine.

Følgende skal være på plads før Fase 0:

| Afhængighed | Formål | Installeres af bootstrap? |
| --- | --- | --- |
| Linux med Bash og `systemd` | k3s kører som en host-tjeneste | Nej |
| `sudo` | k3s-installation og poster i `/etc/hosts` | Nej |
| Netadgang og `curl` | Henter k3s og Helm | Nej |
| `kubectl` | Verificerer noden og opretter namespaces | **Nej** |
| `openssl` | Genererer throwaway-password i Fase 1 | Nej |
| `git` og eventuelt GPG | Klone, commits og signerede commits | Nej |
| `mdbook` `v0.5.4` | Bygger lærings- og referencebogen | Nej |
| `k3s` | Enkelt-node Kubernetes | Ja, hvis den mangler |
| `helm` | Installerer Jenkins-chartet | Ja, i `~/.local/bin` |
| CPU, RAM og disk | Jenkins kræver plads til controller, PVC og systempods | Nej |

Den nuværende erstatningsmaskine er kontrolleret 2026-12-04 som Debian 13
(`x86_64`) med 3,7 GiB RAM og cirka 1 GiB ledig. Det er mindre end den
oprindelige maskine, så luk tunge programmer før Jenkins startes, og vær
forberedt på at justere `jenkins/helm-values.yaml`, hvis controlleren ikke kan
planlægges.

### Installér `kubectl` på Debian x86_64

```bash
kubectl_version="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -fsSLo /tmp/kubectl \
  "https://dl.k8s.io/release/${kubectl_version}/bin/linux/amd64/kubectl"
sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
kubectl version --client
```

Brug `arm64` i stedet for `amd64`, hvis `uname -m` viser `aarch64`. På andre
platforme følges Kuberneteses officielle installationsvejledning.

## Hurtig start af laboratoriemiljøet

```bash
command -v curl openssl git kubectl
export PATH="$HOME/.local/bin:$PATH" # gør bootstrap-installeret Helm synlig
git config core.hooksPath .githooks
./lab/k3s/bootstrap.sh --with-hosts
kubectl get nodes
kubectl get pods -A
```

Bootstrap-scriptet er idempotent og installerer kun k3s og Helm, hvis de mangler.
Det stopper nu med en tydelig fejl, hvis `kubectl` eller `curl` mangler.
`~/.kube/config` oprettes automatisk ud fra `/etc/rancher/k3s/k3s.yaml`, når k3s
er startet.

Bootstrap installerer i øjeblikket de nyeste k3s- og Helm-versioner; hostens
værktøjsversioner er ikke pinnede. Notér dem som en del af Fase 0-beviset:

```bash
k3s --version
kubectl version --client
helm version
```

Jenkins installeres ikke af Fase 0; se den pinnede installationskommando i
[`docs/laerebog/fase-1/`](docs/laerebog/fase-1).

Se [`PLAN.md`](PLAN.md) for status og den fulde rækkefølge.
