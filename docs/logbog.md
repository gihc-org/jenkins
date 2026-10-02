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
