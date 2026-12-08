# ADR 0001: mdBook som samlet lærings- og driftsdokumentation

**Status:** Vedtaget 2026-12-08

**Fase:** Tværgående dokumentationsspor under Fase 0

**Branch:** `docs/mdbook-omstrukturering`

## Kontekst

Projektet skal både være en aktiv lærebog og et konkret opslags- og
driftsværktøj. Den nuværende dokumentation blander disse formål:

- `docs/faser/` indeholder både læringsmål, teori, kommandoer, verifikation,
  historik og afslutning. `docs/faser/fase-1.md` var 630 linjer før opdelingen.
- `docs/referencer/` blander begrebsforklaring, valg i laboratoriet, kommandoer
  og symptomvejledninger i samme dokument.
- Der findes endnu ingen selvstændige how-to- eller runbook-dokumenter.
- Beviser ligger i faste filnavne, så en ny kørsel kan overskrive den tidligere
  kørsels kontekst.

Fasernes rækkefølge fungerer som læringssti og skal bevares. Problemet er ikke
faserne som idé, men at hvert faseark også fungerer som teori- og
driftshåndbog.

## Baggrund: Diátaxis

Dokumentmodellen er inspireret af [Diátaxis](https://diataxis.fr/), som opdeler
dokumentation efter det behov, læseren har i øjeblikket. Modellen har fire
grundformer:

| Form | Læserens behov | Typisk indhold |
| --- | --- | --- |
| Tutorial | At lære gennem en styret øvelse | En sammenhængende læringssti med små skridt og øvelser |
| How-to | At nå et konkret mål | En genbrugelig procedure med forudsætninger og verifikation |
| Reference | At slå en præcis oplysning op | Fakta, tabeller, versionsnumre, stier og kommandoer |
| Explanation | At forstå hvorfor | Begreber, sammenhænge, tradeoffs og begrundelser |

Diátaxis er et redskab til at kontrollere et dokuments formål, ikke et krav om
at alle fire former skal være separate mapper i enhver dokumentation. I dette
laboratorium svarer **lærebogen** til tutorial-sporet, **howto** og
**runbooks** til handlingsorienteret dokumentation, **reference** til
opslagsværket og **teori** til explanation. En runbook er en operativ
specialisering af how-to: Den tager udgangspunkt i et symptom eller en alarm
frem for et ønske om at udføre en planlagt opgave.

## Beslutning

Vi samler dokumentationen i **én mdBook med flere tydelige dele**. Bogen skal
have fælles navigation og søgning, men hver dokumenttype skal svare på ét
bestemt behov:

| Læserens spørgsmål | Dokumenttype | Kanonisk ansvar |
| --- | --- | --- |
| Hvad skal jeg lære, og i hvilken rækkefølge? | Lærebog | Faser, trin, øvelser, checkpoints og beviser |
| Hvordan virker det, og hvorfor? | Teori | Komponenters samspil, mentale modeller og tradeoffs |
| Hvordan udfører jeg en bestemt opgave? | How-to | Målrettede og genbrugelige procedurer |
| Noget er gået i stykker – hvad gør jeg nu? | Runbook | Symptomer, diagnose, afhjælpning og recovery |
| Hvad er den præcise værdi, version eller kommando? | Reference | Tabeller og fakta til opslag |
| Hvorfor blev det besluttet? | ADR | Beslutning, alternativer og konsekvenser |
| Hvad skete der faktisk? | Bevis og logbog | Dateret output, miljø, kommando og resultat |

Faserne bevares som lærebogens kapitelrækkefølge. Et faseafsnit må gerne give
en kort begrundelse for et trin, men den uddybende teori skal ligge i et
teorikapitel.

## Målbillede

```text
book.toml
docs/
├── SUMMARY.md
├── index.md
├── laerebog/
│   ├── index.md
│   └── fase-N/
│       ├── index.md
│       ├── 01-<trin>.md
│       ├── 02-<trin>.md
│       └── bevis.md
├── teori/
│   └── <emne>.md
├── howto/
│   └── <opgave>.md
├── runbooks/
│   └── <symptom-eller-alarm>.md
├── reference/
│   ├── versioner-og-images.md
│   ├── komponenter-og-porte.md
│   └── ordliste.md
├── beslutninger/
│   └── NNNN-<beslutning>.md
├── bevis/
│   └── fase-N/
│       └── <dato>-<trin>/
│           ├── manifest.md
│           └── <rå-output>
└── historik/
    └── logbog.md
```

`PLAN.md` og `TODO.md` forbliver uden for bogen som projektets operationelle
status og handover. `README.md` skal være en kort indgang til repository og
bog.

## Dokumentkontrakter

### Lærebog

Fasens forside beskriver formål, forudsætninger, læringsmål, trinrækkefølge,
beviskrav og afslutningskriterier.

Hvert trin bevarer de fire faste dele **Gør / Forventet / Hvorfor / Skriv**.
`Hvorfor` skal være kort og linke til den relevante teori. Et trin skal også
vise status, forudsætninger, bevis og eventuelt en relateret runbook.

### Teori

Et teorikapitel skal kunne læses uden at følge en bestemt fase. Det indeholder:

- kort svar og mental model;
- hvordan komponenterne hænger sammen;
- hvorfor laboratoriet har valgt løsningen;
- tradeoffs og vigtige fælder;
- hvilke versioner forklaringen gælder for;
- kilder og relaterede dokumenter.

Aktuel maskinstatus og historiske snapshots hører i `reference/`, `historik/`
eller beviset, ikke i teorien.

### How-to

En how-to beskriver én opgave og skal kunne bruges uden at læse hele
lærebogen. Den indeholder mål, forudsætninger, trin, forventet resultat,
verifikation, rollback og links til relevante runbooks.

### Runbook

En runbook tager udgangspunkt i et symptom eller en alarm og indeholder:

- symptom og konsekvens;
- første sikre, læsende undersøgelser;
- beslutningstræ for diagnose;
- midlertidig afhjælpning og permanent rettelse;
- verifikation, rollback og eskalering;
- sidst afprøvet og relevant bevis.

### Reference

Reference er tabel- og faktatung: versioner, images, navne, namespaces, hosts,
porte, stier og kommandomatricer. Lange læringsforløb og
fejlfindingsprocedurer hører ikke her.

## Navigation og ejerskab

`docs/SUMMARY.md` er kurateret navigation, ikke en spejling af filsystemet.
Forsiden skal have fire tydelige indgange:

1. **Jeg vil lære:** lærebogen.
2. **Jeg skal udføre en opgave:** how-to.
3. **Jeg fejlfinder:** runbooks.
4. **Jeg slår op eller vil forstå:** teori og reference.

En oplysning skal have ét kanonisk hjem. De øvrige dokumenter linker til den.
Det gælder især kommandoblokke og fulde procedurer, som ikke skal vedligeholdes
i både lærebog og how-to uden en bevidst grund.

## Aktiv bog og friskhed

Sider med versionsafhængigt indhold skal have metadata for:

- status;
- gældende versioner eller miljø;
- sidst verificeret;
- bevis;
- relaterede dokumenter.

Status-emoji og gamle datoer skal ikke indgå i overskrifter. `PLAN.md` forbliver
autoritativ for projektets aktuelle fase og næste skridt. Teori og runbooks
bruger deres egne verifikationsdatoer, fordi de ændrer sig efter et andet
forløb end faserne.

Vigtige kørsler skal bevares som daterede bevismapper med en `manifest.md`.
Tidligere beviser må ikke overskrives af en ny kørsel. En manifest skal som
minimum angive maskine, værktøjsversioner, git-commit, kommando og resultat.

## mdBook

Bogen bygges fra repositoryets `docs/`-mappe med `book.toml` i roden.
Genereret output skal ligge i `book/` og være ignoreret i git.

`mdbook` `v0.5.4` er installeret lokalt. CI installerer samme version, og både
lokal og automatisk kontrol kører `./scripts/check-docs.sh`.

## Migrering

Migreringen sker trinvist for at undgå en stor omskrivning med brudte links:

1. Opret `book.toml`, `docs/SUMMARY.md` og en ny forside.
2. Skab lærebogens faseindgange uden straks at ændre alt indhold.
3. Split `docs/faser/fase-1.md` i en kort faseoversigt og små trinsider.
4. Split `docs/faser/fase-0.md` med samme faseoversigt og trinsstruktur.
5. Flyt fasebaggrunden til emneopdelte sider under `docs/teori/`.
6. Opdel de nuværende referencer i teori, how-to og runbooks.
7. Gennemgå og udbyg how-to- og runbookdækningen for de aktive faser.
8. Færdiggør og validér referencekapitlet.
9. Flyt relevante arkitekturvalg til ADR'er og logbogen til `historik/`.
10. Tilføj linkkontrol og byg bogen i CI.
11. Genoptag Fase 1, trin 2, når dokumentationsgrundlaget er stabilt.

Der må ikke flyttes materiale og samtidig ændres den faglige betydning i samme
skridt. En ren flytning skal kunne genkendes i git-diffen.

## Konsekvenser

Fordele:

- lærebogen får én klar narrativ rækkefølge;
- teori og driftsprocedurer kan slås op uden fasestøj;
- runbooks kan findes på symptomer under pres;
- fælles søgning og navigation gør ikke indholdet afhængigt af filsystemet;
- daterede beviser bevarer kørslernes kontekst.

Ulemper:

- der er flere dokumenttyper og dermed behov for redaktionel disciplin;
- lærebog og how-to kan friste til at duplikere kommandoer;
- migreringen kræver linkkontrol og flere små commits.

## Rollback

Migreringen er dokumentations- og kodeændringer uden runtime-effekt. Rollback
sker med `git revert` af migreringscommits. Branchen kan forlades uden at ændre
den kørende klynge.

## Definition of done for migreringen

Migreringen er færdig, når:

- `mdbook build` kan bygge bogen uden fejl;
- alle interne links kontrolleres;
- faserne stadig udgør en sammenhængende læringssti;
- eksisterende beviser og logbog er bevaret;
- `PLAN.md`, `TODO.md`, `README.md` og `AGENTS.md` beskriver samme model;
- løbende kapitler er verificeret mod den aktive maskine.

## Relaterede dokumenter

- [PLAN.md](https://github.com/gihc-org/jenkins/blob/trunk/PLAN.md)
- [TODO.md](https://github.com/gihc-org/jenkins/blob/trunk/TODO.md)
- [README.md](https://github.com/gihc-org/jenkins/blob/trunk/README.md)
- [AGENTS.md](https://github.com/gihc-org/jenkins/blob/trunk/AGENTS.md)
- [Arkitektur](../arkitektur.md)
