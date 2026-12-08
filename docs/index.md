# Jenkins & Kubernetes-laboratoriet

Denne bog samler laboratoriets læringsforløb, teori, konkrete procedurer og
driftsviden. Faserne udgør den røde læringssti, mens teori, how-to, runbooks og
reference senere bliver selvstændige dele med hvert sit ansvar.

> **Bogen er under omstrukturering.** Den nuværende navigation viser de
> eksisterende fase- og referencedokumenter. Deres indhold flyttes først i de
> næste migreringstrin, så de nuværende links og beviser forbliver stabile.

## Vælg vej

### Jeg vil lære

Følg laboratoriet i den rækkefølge, kompetencerne bygges op:

1. [Læringsstien](laerebog/index.md)
2. [Fase 0 – Miljø, git og grundlag](laerebog/fase-0/index.md)
3. [Fase 1 – Jenkins på k3s med JCasC](laerebog/fase-1/index.md)

Faserne bevarer arbejdsformen **Gør / Forventet / Hvorfor / Skriv**.

### Jeg skal udføre en opgave

Brug det aktuelle trin i lærebogen som procedure. Efterhånden udtrækkes de
genbrugelige opgaver til `howto/`, så de kan bruges uden at læse hele
faseforløbet.

### Jeg fejlfinder

Brug foreløbig afsnittene om symptomer og fælder i
[referenceoversigten](referencer/README.md). De udvides senere til
symptomdrevne runbooks.

### Jeg slår op eller vil forstå

- [Arkitektur](arkitektur.md) forklarer, hvordan k3s-laboratoriet hænger sammen.
- [Referencerne](referencer/README.md) går i dybden med enkelte emner.
- [Beslutninger](beslutninger/0001-mdbook-dokumentationsmodel.md) dokumenterer
  varige valg og deres begrundelser.
- [Logbogen](logbog.md) viser, hvad der blev gjort, og hvorfor.

## Om laboratoriet

Laboratoriet er et lille Jenkins as a Service-miljø på en enkelt k3s-node.
Jenkins skal konfigureres fra git gennem JCasC, og senere faser tilføjer
pipelines, Kubernetes-agenter, image-builds, Git-integration, kvalitetsgates,
secrets og driftsøvelser.

Projektets operationelle status og næste skridt ligger i repositoryets
`PLAN.md` og `TODO.md`. De er bevidst holdt uden for bogen, fordi de beskriver
arbejdet med at vedligeholde og udføre laboratoriet.
