# Logbog

Korte, daterede noter om hvad der er bygget, hvad der drillede, og hvad du
lærte. Hold det til nogle få linjer pr. post – pointen er at kunne genlæse
forløbet og bruge det til samtaler.

## Skabelon

```
### ÅÅÅÅ-MM-DD – Fase N: <tema>
- Byggede: <hvad kom op at køre>
- Drillede: <hvad var svært, og hvordan løste du det>
- Bevis: <fil / job / test / log>
- Næste: <ét konkret skridt>
```

---

### 2026-10-02 – Fase 0: Plan og grundlag
- Byggede: plan, AGENTS.md og skelet til laboratoriet lagt i git.
- Drillede: maskinen har ingen Docker-daemon, så image-builds skal køre med
  Kaniko/BuildKit i pods.
- Bevis: `PLAN.md`, `AGENTS.md`, `lab/k3s/bootstrap.sh`.
- Næste: kør bootstrap-scriptet og bekræft `kubectl get nodes`.

### 2026-10-07 – Fase 0: rollback afprøvet i praksis
- Byggede: `lab/lib/common.sh` plus rollback-scripts til Fase 0 og Fase 1.
- Drillede: `--keep-k3s` slettede `jenkins`-namespacet og dermed Helm-releasen,
  så Fase 1 skulle installeres forfra. Rollback flyttede også kubeconfig, selvom
  klyngen blev beholdt, og `/etc/hosts` blev ryddet uden at bootstrap
  gendannede posterne. Alle tre ting er nu rettet eller advaret om.
- Bevis: `docs/bevis/` (kommer), `git log`.
- Næste: installer Jenkins igen og fang beviset i `docs/bevis/fase-1/`.

### 2026-10-07 – Fase 1: chartet valideret med helm template
- Byggede: `helm template` mod det rigtige Jenkins-chart; manifesterne ligger i
  `docs/bevis/fase-1/rendered.yaml`.
- Drillede: chartet afbrød først med `[PLUGIN CONFLICT]`, fordi
  `additionalPlugins` gentog de fire plugins, chartet selv pinner (kubernetes,
  workflow-aggregator, git, configuration-as-code). Dem er fjernet – nu renderer
  det rent. Læren: `helm repo add` installerer intet, og konfiguration skal
  valideres med en kørsel, ikke læses.
- Bevis: 706 linjer, ingress-host `jenkins.lab.local`, PVC på `local-path`,
  JCasC-systembeskeden i ConfigMap'en.
- Næste: opret admin-secret og kør `helm upgrade --install`.

### 2026-10-07 – Planen lagt om: ét skridt ad gangen
- Byggede: `PLAN.md` er nu et kort overblik (489 → 154 linjer), og de præcise
  skridt ligger i fase-arkene. `docs/faser/fase-1.md` er skrevet om til otte
  trin med Gør / Forventet / Hvorfor / Skriv. `docs/arkitektur.md` forklarer
  hvad en node er, og hvorfor k3s' control plane ikke er pods.
- Drillede: planen var blevet for lang at læse forfra, og de senere faser tog
  pladsen fra den fase, vi faktisk er i. Nu læses ét dokument ad gangen, og
  fase-arkene for 2–9 oprettes først, når vi når dem.
- Bevis: `PLAN.md`, `docs/faser/fase-1.md`, `docs/arkitektur.md`.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.

### 2026-10-08 – TODO.md som indgang for en ny session
- Byggede: `TODO.md` med næste skridt, kendte fælder og en start-prompt, så en
  ny session kan komme i gang uden at læse hele historikken. Status bliver i
  `PLAN.md`, så den ikke findes to steder.
- Drillede: de ting, der har kostet tid undervejs — `-w` der blokerer,
  `--keep-k3s` der sletter namespaces, og credentials-blokken — stod kun i
  samtalen. Nu står de i filen.
- Bevis: `TODO.md`, `README.md`, `AGENTS.md`.
- Næste: trin 2 i fase-1-arket – opret `jenkins-admin`-secret'en.
