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
