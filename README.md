# Jenkins & Kubernetes-laboratorium

Dette repo er et trænings- og porteføljeprojekt, der genopbygger praktiske
Jenkins-kompetencer (pipelines, JCasC, driftsfejlfinding) i et lille,
realistisk **k3s**-baseret setup – et "Jenkins as a Service" i det små.

Projektet tager udgangspunkt i jobopslaget i [`Opslag`](Opslag) (Udviklings- og
Forenklingsstyrelsen, DevOps Operations Engineer / SRE med fokus på JaaS) og i
CV'et i [`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml).

## Hvad er i repoet

| Fil | Indhold |
| --- | --- |
| [`TODO.md`](TODO.md) | Indgang for en ny session: næste skridt, fælder og en start-prompt. **Start her.** |
| [`PLAN.md`](PLAN.md) | Overblik: mål, status, fase-tabel og kravmapping fra opslaget. |
| [`docs/faser/`](docs/faser) | Arbejdsarkene med de præcise skridt, ét pr. fase. |
| [`AGENTS.md`](AGENTS.md) | Instruktioner til coding agents, der arbejder i dette repo. |
| [`Opslag`](Opslag) | Jobopslaget (kilde). |
| [`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml) | CV (kilde). |

De to kildefiler er personligt materiale og holdes lokalt (ikke versioneret i
git), så repoet kan deles. De ligger stadig i mappen og bruges som baggrund for
`PLAN.md`.

## Kerneidé

Vi kører Jenkins i **k3s** på denne maskine og bygger trinvist de kompetencer
op, opslaget efterspørger: JCasC, Groovy shared libraries, dynamiske
Kubernetes-agenter, container-images, Git/GitHub-integration, kvalitetsgates,
secrets-håndtering og – ikke mindst – fejlfinding på en platform, der er i
drift ("You build it, you run it").

Alt, hvad der bygges, versioneres i git, så det samtidig kan bruges som konkret
bevis til en samtale.

## Hurtig start (efter Fase 0 i planen)

```bash
./lab/k3s/bootstrap.sh        # installerer k3s + helm + kubectl-kontekst
kubectl get nodes             # skal vise noden som Ready
```

Se [`PLAN.md`](PLAN.md) for den fulde rækkefølge.
