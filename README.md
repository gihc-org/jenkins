# Jenkins & Kubernetes-laboratorium

Dette repo er mit forberedelses- og referenceprojekt til rollen som DevOps
Operations Engineer / SRE med fokus på Jenkins as a Service (JaaS). Jeg har fået
stillingen og bruger laboratoriet til at genopfriske og dokumentere de
kompetencer, rollen kræver, i et lille, realistisk **k3s**-baseret setup.

Projektet tager udgangspunkt i jobopslaget i [`Opslag`](Opslag) og CV'et i
[`2026-09-22_ufst-2-jenkins.toml`](2026-09-22_ufst-2-jenkins.toml).
Jobopslaget er den faglige kravbaseline, og CV'et viser udgangspunktet.

## Hvad er i repoet

| Fil | Indhold |
| --- | --- |
| [`TODO.md`](TODO.md) | Indgang for en ny session: næste skridt, fælder og en start-prompt. **Start her.** |
| [`PLAN.md`](PLAN.md) | Overblik: mål, status, fase-tabel og kravmapping fra opslaget. |
| [`docs/faser/`](docs/faser) | Arbejdsarkene, ét pr. fase: først teori om komponenterne, derefter de præcise skridt. |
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

Alt, hvad der bygges, versioneres i git. Det giver et referenceværk, hvor
arkitektur, konfiguration, fejlfinding og kørselsbevis kan genfindes og
genbruges i det daglige arbejde.

## Hurtig start af laboratoriemiljøet

```bash
./lab/k3s/bootstrap.sh --with-hosts  # k3s, helm, namespaces og *.lab.local
kubectl get nodes                    # skal vise noden som Ready
```

Bootstrap-scriptet er idempotent og installerer kun k3s og Helm, hvis de mangler.
Jenkins installeres ikke af Fase 0; se den pinnede installationskommando i
[`docs/faser/fase-1.md`](docs/faser/fase-1.md).

Se [`PLAN.md`](PLAN.md) for status og den fulde rækkefølge.
